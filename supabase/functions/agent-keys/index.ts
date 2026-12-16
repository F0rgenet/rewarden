// Edge Function: управление ключами ИИ-агентов из приложения.
// Требует JWT юзера. POST — создать ключ (сырой показывается один раз),
// DELETE /{id} — отозвать.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const supabase = createClient(
  Deno.env.get('SUPABASE_URL') ?? '',
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
);

async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest(
    'SHA-256',
    new TextEncoder().encode(text),
  );
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

function generateAgentKey(): string {
  const bytes = new Uint8Array(24);
  crypto.getRandomValues(bytes);
  const hex = [...bytes].map((b) => b.toString(16).padStart(2, '0')).join('');
  return `rwagd_${hex}`;
}

async function getAuthUser(request: Request) {
  const token = (request.headers.get('Authorization') ?? '').replace(
    'Bearer ',
    '',
  );
  if (!token) {
    return null;
  }
  const { data } = await supabase.auth.getUser(token);
  return data.user ?? null;
}

Deno.serve(async (request) => {
  const cors = {
    headers: {
      'Content-Type': 'application/json',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': '*',
      'Access-Control-Allow-Methods': 'POST, DELETE, OPTIONS',
    },
  };

  if (request.method === 'OPTIONS') {
    return new Response('ok', cors);
  }

  const user = await getAuthUser(request);
  if (!user) {
    return new Response(JSON.stringify({ error: 'Not authenticated' }), {
      status: 401,
      ...cors,
    });
  }

  const url = new URL(request.url);
  const tokenId = url.searchParams.get('id');

  if (request.method === 'POST') {
    const { name } = await request.json();
    const rawKey = generateAgentKey();
    const keyHash = await sha256Hex(rawKey);

    const { data: row, error } = await supabase
      .from('agent_tokens')
      .insert({
        user_id: user.id,
        name: (name ?? 'Агент').toString().slice(0, 60) || 'Агент',
        key_hash: keyHash,
      })
      .select('id, name, created_at')
      .single();

    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 500,
        ...cors,
      });
    }

    // Сырой ключ возвращается ровно один раз — в БД только хеш
    return new Response(JSON.stringify({ token: row, agent_key: rawKey }), cors);
  }

  if (request.method === 'DELETE' && tokenId) {
    await supabase
      .from('agent_tokens')
      .update({ revoked: true })
      .eq('id', tokenId)
      .eq('user_id', user.id);
    return new Response(JSON.stringify({ status: 'revoked' }), cors);
  }

  return new Response(JSON.stringify({ error: 'Unsupported request' }), {
    status: 400,
    ...cors,
  });
});
