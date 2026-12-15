// Edge Function: генерация изображения награды.
// Принимает { reward_id }, строит промпт из данных награды, рисует предмет
// с прозрачным фоном через Polza.ai, сохраняет PNG в Storage и обновляет
// rewards.image_path + generation_status. Ключи хранятся только на сервере.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const POLZA_API_KEY = Deno.env.get('POLZA_API_KEY') ?? '';
const POLZA_IMAGE_MODEL =
  Deno.env.get('POLZA_IMAGE_MODEL') ?? 'openai/gpt-image-2.5-flare';
const POLZA_FALLBACK_MODEL =
  Deno.env.get('POLZA_FALLBACK_MODEL') ?? 'bytedance/seedream-4.5';

const CATEGORY_PROMPT: Record<string, string> = {
  drinks: 'beverage, drink or snack',
  entertainment: 'entertainment item like headphones, console or tickets',
  shopping: 'desirable purchase item',
  other: 'personal treat item',
};

function buildPrompt(title: string, description: string | null, category: string): string {
  const hint = CATEGORY_PROMPT[category] ?? CATEGORY_PROMPT.other;
  return [
    `3D cartoon game asset of "${title}" (${hint}).`,
    description ? `Details: ${description}.` : '',
    'Single centered object, cute rounded shapes, glossy plastic material,',
    'rich orange and violet color palette.',
    'Lighting is pre-matched for overlay on a dark purple card background:',
    'warm orange key light from the bottom-left, soft violet rim light from the top-right,',
    'no ground shadow, no reflection below the object.',
    'Isolated on a fully transparent background (PNG with alpha).',
    'No text, no labels, no watermark, no frame.',
  ]
    .filter(Boolean)
    .join(' ');
}

// Часть провайдеров отдают только url — скачиваем картинку сами.
async function resolveImageBytes(payload: unknown): Promise<Uint8Array> {
  const item = (payload as { data?: Array<{ b64_json?: string; url?: string }> })
    ?.data?.[0];
  if (item?.b64_json) {
    const binary = atob(item.b64_json);
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) {
      bytes[i] = binary.charCodeAt(i);
    }
    return bytes;
  }
  if (item?.url) {
    const imageResponse = await fetch(item.url);
    if (!imageResponse.ok) {
      throw new Error(`Failed to download image: ${imageResponse.status}`);
    }
    return new Uint8Array(await imageResponse.arrayBuffer());
  }
  throw new Error('No image data in provider response');
}

class PolzaBalanceError extends Error {
  constructor() {
    super('Polza.ai balance is empty — top up at polza.ai');
  }
}

async function generateImage(prompt: string): Promise<Uint8Array> {
  const attempt = async (model: string) => {
    const response = await fetch('https://polza.ai/api/v2/images/generations', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${POLZA_API_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model,
        prompt,
        size: '1024x1024',
        background: 'transparent',
        output_format: 'png',
        response_format: 'b64_json',
      }),
    });
    if (!response.ok) {
      const text = await response.text();
      if (response.status === 402 || text.includes('INSUFFICIENT_BALANCE')) {
        throw new PolzaBalanceError();
      }
      throw new Error(`Polza ${model} ${response.status}: ${text.slice(0, 300)}`);
    }
    const payload = await response.json();
    return await resolveImageBytes(payload);
  };

  try {
    return await attempt(POLZA_IMAGE_MODEL);
  } catch (primaryError) {
    if (primaryError instanceof PolzaBalanceError) {
      throw primaryError;
    }
    console.error(primaryError);
    return await attempt(POLZA_FALLBACK_MODEL);
  }
}

Deno.serve(async (request) => {
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  );

  // Проверяем JWT вызывающего пользователя
  const authHeader = request.headers.get('Authorization') ?? '';
  const token = authHeader.replace('Bearer ', '');
  const { data: userData, error: authError } = await supabase.auth.getUser(token);
  if (authError || !userData.user) {
    return new Response(JSON.stringify({ error: 'Not authenticated' }), {
      status: 401,
    });
  }
  const userId = userData.user.id;

  const { reward_id: rewardId } = await request.json();
  if (!rewardId) {
    return new Response(JSON.stringify({ error: 'reward_id is required' }), {
      status: 400,
    });
  }

  const { data: reward, error: fetchError } = await supabase
    .from('rewards')
    .select('id, user_id, title, description, category')
    .eq('id', rewardId)
    .single();

  if (fetchError || !reward || reward.user_id !== userId) {
    return new Response(JSON.stringify({ error: 'Reward not found' }), {
      status: 404,
    });
  }

  await supabase
    .from('rewards')
    .update({ generation_status: 'generating_image' })
    .eq('id', rewardId);

  try {
    const prompt = buildPrompt(
      reward.title,
      reward.description,
      reward.category,
    );
    const bytes = await generateImage(prompt);
    const path = `users/${userId}/rewards/${rewardId}.png`;

    const { error: uploadError } = await supabase.storage
      .from('reward-images')
      .upload(path, bytes, {
        contentType: 'image/png',
        upsert: true,
      });
    if (uploadError) {
      throw new Error(`Storage upload failed: ${uploadError.message}`);
    }

    await supabase
      .from('rewards')
      .update({ image_path: path, generation_status: 'completed' })
      .eq('id', rewardId);

    await supabase.from('reward_generations').insert({
      reward_id: rewardId,
      user_id: userId,
      status: 'completed',
      generated_prompt: prompt,
      completed_at: new Date().toISOString(),
    });

    return new Response(JSON.stringify({ status: 'completed', image_path: path }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    console.error(message);
    await supabase
      .from('rewards')
      .update({ generation_status: 'failed' })
      .eq('id', rewardId);
    await supabase.from('reward_generations').insert({
      reward_id: rewardId,
      user_id: userId,
      status: 'failed',
      error_message: message.slice(0, 500),
      completed_at: new Date().toISOString(),
    });
    return new Response(JSON.stringify({ error: message }), { status: 502 });
  }
});
