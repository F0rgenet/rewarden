// Edge Function: обмен ключа агента на JWT юзера.
// POST { "agent_key": "rwagd_..." } -> { access_token, refresh_token, expires_at, user_id }
// Минтит сессию юзера через admin generateLink + verifyOtp (как приложение):
// агент действует от имени владельца ключа, RLS и RPC-экономика те же.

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
    return new Response(JSON.stringify({ error: 'agent_key is required' }), {
      status: 400,
      ...cors,
    });
  }

  const keyHash = await sha256Hex(agentKey);
  const { data: token, error: lookupError } = await supabase
    .from('agent_tokens')
    .select('id, user_id, revoked, agent_email, agent_password')
    .eq('key_hash', keyHash)
    .single();

  if (lookupError || !token || token.revoked) {
    return new Response(JSON.stringify({ error: 'Invalid agent key' }), {
      status: 401,
      ...cors,
    });
  }

  // Минтим magic-link и сразу верифицируем — GoTrue отдаёт сессию юзера
  const { data: link, error: linkError } = await supabase.auth.admin.generateLink({
    type: 'magiclink',
    email: token.agent_email,
  });
  const otp = link?.properties?.email_otp;
  if (linkError || !otp) {
    console.error('generate_link failed:', linkError?.message);
    return new Response(JSON.stringify({ error: 'Failed to mint session' }), {
      status: 500,
      ...cors,
    });
  }

  const { data: verifyData, error: verifyError } = await supabase.auth.verifyOtp({
    type: 'magiclink',
    email: token.agent_email,
    token: otp,
  });
  if (verifyError || !verifyData?.session) {
    console.error('verify failed:', verifyError?.message);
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
      access_token: verifyData.session.access_token,
      refresh_token: verifyData.session.refresh_token,
      expires_at: verifyData.session.expires_at,
      user_id: token.user_id,
    }),
    cors,
  );
});
