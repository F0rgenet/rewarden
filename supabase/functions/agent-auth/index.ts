// Edge Function: обмен ключа агента на JWT юзера.
// POST { "agent_key": "rwagd_..." } -> { access_token, expires_at, profile }
// Возвращает настоящую сессию юзера: агент действует от его имени,
// RLS и RPC-экономика применяются как в приложении.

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

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', {
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': '*',
        'Access-Control-Allow-Methods': 'POST, OPTIONS',
      },
    });
  }

  const cors = {
    headers: {
      'Content-Type': 'application/json',
      'Access-Control-Allow-Origin': '*',
    },
  };

  const { agent_key: agentKey } = await request.json();
  if (!agentKey || typeof agentKey !== 'string' || !agentKey.startsWith('rwagd_')) {
    return new Response(
      JSON.stringify({ error: 'agent_key is required' }),
      { status: 400, ...cors },
    );
  }

  const keyHash = await sha256Hex(agentKey);
  const { data: token, error } = await supabase
    .from('agent_tokens')
    .select('id, user_id, revoked')
    .eq('key_hash', keyHash)
    .single();

  if (error || !token || token.revoked) {
    return new Response(JSON.stringify({ error: 'Invalid agent key' }), {
      status: 401,
      ...cors,
    });
  }

  const { data: profile } = await supabase
    .from('profiles')
    .select('id')
    .eq('id', token.user_id)
    .single();
  if (!profile) {
    return new Response(JSON.stringify({ error: 'User not found' }), {
      status: 401,
      ...cors,
    });
  }

  const { data: link, error: linkError } = await supabase.auth.admin.generateLink({
    type: 'magiclink',
    email: (await supabase.auth.admin.getUserById(token.user_id)).data.user
      ?.email ?? '',
  });
  if (linkError || !link?.properties?.email_otp) {
    return new Response(JSON.stringify({ error: 'Failed to mint session' }), {
      status: 500,
      ...cors,
    });
  }

  const { data: session, error: otpError } = await supabase.auth.admin.verifyOtp({
    type: 'magiclink',
    email: link.user.email,
    token: link.properties.email_otp,
  });
  if (otpError || !session?.session) {
    return new Response(JSON.stringify({ error: 'Failed to verify session' }), {
      status: 500,
      ...cors,
    });
  }

  await supabase
    .from('agent_tokens')
    .update({ last_used_at: new Date().toISOString() })
    .eq('id', token.id);

  return new Response(
    JSON.stringify({
      access_token: session.session.access_token,
      refresh_token: session.session.refresh_token,
      expires_at: session.session.expires_at,
      user_id: token.user_id,
    }),
    cors,
  );
});
