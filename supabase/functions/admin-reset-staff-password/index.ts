// Five Star ERP — Supabase Edge Function: admin-reset-staff-password
//
// Allows an authenticated employee with `can_manage_employees` (e.g., Owner)
// to reset a staff member's Supabase Auth password (and optionally clear their
// synced PIN) without ever storing plaintext passwords in the database.
//
// Deploy with JWT verification enabled (default):
//   supabase functions deploy admin-reset-staff-password
//
// Auto-injected by Supabase:
//   SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const MIN_PASSWORD_LENGTH = 6;

interface ResetPasswordRequest {
  employee_id?: string;
  new_password?: string | null;
  clear_pin?: boolean;
}

function jsonResponse(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' },
  });
}

async function hasPermission(
  adminClient: ReturnType<typeof createClient>,
  orgId: string,
  employeeId: string,
  roleId: string,
  permissionKey: string,
): Promise<boolean> {
  const { data: overrideRow } = await adminClient
    .from('employee_permission_overrides')
    .select('allowed')
    .eq('org_id', orgId)
    .eq('employee_id', employeeId)
    .eq('permission_key', permissionKey)
    .is('archived_at', null)
    .maybeSingle();
  if (overrideRow) {
    return overrideRow.allowed === true;
  }

  const { data: rolePerm } = await adminClient
    .from('role_permissions')
    .select('permission_key')
    .eq('org_id', orgId)
    .eq('role_id', roleId)
    .eq('permission_key', permissionKey)
    .is('archived_at', null)
    .maybeSingle();
  return rolePerm != null;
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

  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return jsonResponse(401, { error: 'unauthorized' });
  }

  const callerClient = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authHeader } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: userData, error: userErr } = await callerClient.auth.getUser();
  if (userErr || !userData?.user) {
    return jsonResponse(401, { error: 'unauthorized' });
  }

  const adminClient = createClient(supabaseUrl, supabaseServiceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: actor } = await adminClient
    .from('employees')
    .select('id, org_id, role_id')
    .eq('auth_user_id', userData.user.id)
    .eq('is_active', true)
    .is('archived_at', null)
    .maybeSingle();
  if (!actor) {
    return jsonResponse(403, { error: 'forbidden' });
  }

  const allowed = await hasPermission(
    adminClient,
    actor.org_id,
    actor.id,
    actor.role_id,
    'can_manage_employees',
  );
  if (!allowed) {
    return jsonResponse(403, { error: 'forbidden' });
  }

  let body: ResetPasswordRequest;
  try {
    body = await req.json();
  } catch {
    return jsonResponse(400, { error: 'invalid_json' });
  }

  const targetId = (body.employee_id ?? '').trim();
  const newPassword = body.new_password ?? null;
  const clearPin = body.clear_pin === true;

  if (!targetId || (!newPassword && !clearPin)) {
    return jsonResponse(400, { error: 'invalid_request' });
  }
  if (newPassword !== null && newPassword.length < MIN_PASSWORD_LENGTH) {
    return jsonResponse(400, { error: 'password_too_short' });
  }

  const { data: target } = await adminClient
    .from('employees')
    .select('id, org_id, auth_user_id')
    .eq('org_id', actor.org_id)
    .eq('id', targetId)
    .is('archived_at', null)
    .maybeSingle();
  if (!target) {
    return jsonResponse(404, { error: 'employee_not_found' });
  }

  if (newPassword !== null) {
    if (!target.auth_user_id) {
      return jsonResponse(400, { error: 'employee_not_linked' });
    }
    const { error: resetError } = await adminClient.auth.admin.updateUserById(
      target.auth_user_id,
      { password: newPassword },
    );
    if (resetError) {
      return jsonResponse(500, { error: 'password_reset_failed' });
    }
  }

  if (clearPin) {
    const { data: seqRow } = await adminClient.rpc('next_sync_seq', {
      p_org_id: actor.org_id,
    });
    const { error: clearError } = await adminClient
      .from('employees')
      .update({
        pin_hash: null,
        pin_salt: null,
        edited_at: new Date().toISOString(),
        updated_by: actor.id,
        ...(typeof seqRow === 'number' ? { sync_seq: seqRow } : {}),
      })
      .eq('org_id', actor.org_id)
      .eq('id', target.id);
    if (clearError) {
      return jsonResponse(500, { error: 'pin_clear_failed' });
    }
  }

  return jsonResponse(200, {
    ok: true,
    employee_id: target.id,
    password_reset: newPassword !== null,
    pin_cleared: clearPin,
  });
});
