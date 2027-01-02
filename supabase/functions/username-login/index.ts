// Five Star ERP — Supabase Edge Function: username-login
//
// Resolves an employee username to its Supabase Auth account strictly
// server-side (never exposing emails to unauthenticated callers) and returns
// a normal Supabase session only when the password is valid.
//
// Deploy with --no-verify-jwt since callers are not signed in yet:
//   supabase functions deploy username-login --no-verify-jwt
//
// Auto-injected by Supabase:
//   SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const USERNAME_PATTERN = /^[a-z0-9._-]{2,64}$/;

interface UsernameLoginRequest {
  username?: string;
  password?: string;
  org_id?: string | null;
}

function jsonResponse(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' },
  });
}

function invalidCredentials(): Response {
  return jsonResponse(401, { error: 'invalid_credentials' });
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }
  if (req.method !== 'POST') {
    return jsonResponse(405, { error: 'method_not_allowed' });
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY');
  const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceKey) {
    return jsonResponse(500, { error: 'server_misconfigured' });
  }

  let body: UsernameLoginRequest;
  try {
    body = await req.json();
  } catch {
    return jsonResponse(400, { error: 'invalid_json' });
  }

  const username = (body.username ?? '').trim().toLowerCase();
  const password = body.password ?? '';
  if (!USERNAME_PATTERN.test(username) || password.length === 0) {
    console.error('[username-login] rejected: invalid_input');
    return invalidCredentials();
  }

  const adminClient = createClient(supabaseUrl, supabaseServiceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  let query = adminClient
    .from('employees')
    .select('id, org_id, branch_id, role_id, name, username, phone, auth_user_id, is_active')
    .ilike('username', username)
    .eq('is_active', true)
    .is('archived_at', null);

  if (body.org_id) {
    query = query.eq('org_id', body.org_id);
  }

  const { data: matches, error: lookupError } = await query.limit(2);
  if (lookupError) {
    console.error('[username-login] rejected: lookup_error', {
      code: lookupError.code,
      message: lookupError.message,
    });
    return invalidCredentials();
  }
  if (!matches || matches.length !== 1) {
    console.error('[username-login] rejected: match_count', {
      count: matches?.length ?? 0,
    });
    return invalidCredentials();
  }

  const employee = matches[0];
  if (!employee.auth_user_id) {
    console.error('[username-login] rejected: missing_auth_user_id');
    return invalidCredentials();
  }

  const { data: userResult, error: userError } = await adminClient.auth.admin.getUserById(
    employee.auth_user_id,
  );
  const email = userResult?.user?.email;
  if (userError || !email) {
    console.error('[username-login] rejected: get_user_failed', {
      status: userError?.status,
      message: userError?.message,
      hasEmail: Boolean(email),
    });
    return invalidCredentials();
  }

  const anonClient = createClient(supabaseUrl, supabaseAnonKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: authData, error: signInError } = await anonClient.auth.signInWithPassword({
    email,
    password,
  });
  if (signInError || !authData.session || !authData.user) {
    console.error('[username-login] rejected: sign_in_failed', {
      status: signInError?.status,
      code: signInError?.code,
      message: signInError?.message,
    });
    return invalidCredentials();
  }

  return jsonResponse(200, {
    access_token: authData.session.access_token,
    refresh_token: authData.session.refresh_token,
    expires_in: authData.session.expires_in,
    token_type: authData.session.token_type,
    email,
    employee,
  });
});

