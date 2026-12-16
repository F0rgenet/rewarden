// Edge Function: управление ключами ИИ-агентов из приложения.
// Требует JWT юзера.
//   POST — создать ключ: генерирует rwagd_-ключ + случайный агентский
//          пароль (через админ-API), возвращает их один раз.
//   DELETE ?id= — отозвать ключ.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const supabase = createClient(
  Deno.env.get('SUPABASE_URL') ?? '',
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
);

const SERVICE_HEADERS = {
  Authorization: `Bearer ${Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''}`,
  apikey: Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  'Content-Type': 'application/json',
};

function generateSecret(prefix: string, bytes = 24): string {
  const raw = new Uint8Array(bytes);
  crypto.getRandomValues(raw);
  const hex = [...raw].map((b) => b.toString(16).padStart(2, '0')).join('');
  return prefix + hex;
}

async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest(
    'SHA-256',
    new TextEncoder().encode(text),
  );
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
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

  const token = (request.headers.get('Authorization') ?? '').replace(
    'Bearer ',
    '',
  );
  const { data: userData, error: userError } = await supabase.auth.getUser(
    token,
  );
  if (userError || !userData.user) {
    return new Response(JSON.stringify({ error: 'Not authenticated' }), {
      status: 401,
      ...cors,
    });
  }
  const user = userData.user;

  const url = new URL(request.url);
  const tokenId = url.searchParams.get('id');

  if (request.method === 'POST') {
    const { name } = await request.json();
    const agentKey = generateSecret('rwagd_');
    const keyHash = await sha256Hex(agentKey);
    const agentPassword = generateSecret('rwpwd_', 24);

    // Устанавливаем агентский пароль юзеру через админ-API
    const passwordResponse = await fetch(
      `${Deno.env.get('SUPABASE_URL')}/auth/v1/admin/users/${user.id}`,
      {
        method: 'PUT',
        headers: SERVICE_HEADERS,
        body: JSON.stringify({ password: agentPassword }),
      },
    );
    if (!passwordResponse.ok) {
      const text = await passwordResponse.text();
      return new Response(
        JSON.stringify({ error: `Password update failed: ${text.slice(0, 200)}` }),
        { status: 500, ...cors },
      );
    }

    const keyHashFinal = await sha256Hex(agentKey);
    const { data: row, error } = await supabase
      .from('agent_tokens')
      .insert({
        user_id: user.id,
        name: (name ?? 'Агент').toString().slice(0, 60) || 'Агент',
        key_hash: keyHashFinal,
        agent_email: user.email ?? '',
        agent_password: agentPassword,
      })
      .select('id, name, created_at')
      .single();

    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 500,
        ...cors,
      });
    }

    // Сырые креды возвращаются ровно один раз — в БД только хеш ключа
    return new Response(
      JSON.stringify({
        token: row,
        agent_key: agentKey,
        agent_password: agentPassword,
        agent_email: user.email,
      }),
      cors,
    );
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
