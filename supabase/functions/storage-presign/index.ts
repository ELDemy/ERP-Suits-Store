// Five Star ERP — Supabase Edge Function: storage-presign
//
// Mints short-lived (5-minute) AWS SigV4 presigned PUT/GET URLs for private
// Backblaze B2 S3-compatible buckets ('five-star-ids' and 'five-star-files').
//
// Required secrets (set in Supabase Dashboard -> Edge Functions -> Secrets):
//   B2_KEY_ID
//   B2_APPLICATION_KEY
//   B2_IDS_BUCKET      (default: five-star-ids)
//   B2_FILES_BUCKET    (default: five-star-files)
//   B2_ENDPOINT        (e.g., https://s3.eu-central-003.backblazeb2.com)
//   B2_REGION          (e.g., eu-central-003)
//
// Auto-injected by Supabase:
//   SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const PRESIGN_EXPIRES_SECONDS = 300;
const CUSTOMER_ID_PURPOSES = new Set(['national_id_front', 'national_id_back']);

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

interface PresignRequest {
  action?: 'upload' | 'download';
  owner_type?: string;
  purpose?: string;
  storage_path?: string;
  branch_id?: string | null;
  content_type?: string | null;
}

function jsonResponse(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' },
  });
}

function isSafeRelativePath(path: string, orgId: string): boolean {
  if (!path || path.startsWith('/') || path.includes('\\')) return false;
  if (path.includes('://') || path.includes('..') || path.includes('?')) return false;
  return path.startsWith(`${orgId}/`) && path.length > orgId.length + 1;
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

  if (overrideRow && typeof overrideRow.allowed === 'boolean') {
    return overrideRow.allowed;
  }

  const { data: rolePerm } = await adminClient
    .from('role_permissions')
    .select('permission_key')
    .eq('org_id', orgId)
    .eq('role_id', roleId)
    .eq('permission_key', permissionKey)
    .is('archived_at', null)
    .maybeSingle();

  return rolePerm !== null;
}

// ---------- Minimal AWS SigV4 Presigner (Web Crypto API) ----------

const encoder = new TextEncoder();

function toHex(buffer: ArrayBuffer): string {
  return Array.from(new Uint8Array(buffer))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

async function hmacSha256(key: ArrayBuffer | Uint8Array, message: string): Promise<ArrayBuffer> {
  const cryptoKey = await crypto.subtle.importKey(
    'raw',
    key,
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  return await crypto.subtle.sign('HMAC', cryptoKey, encoder.encode(message));
}

function encodeRfc3986(input: string): string {
  return encodeURIComponent(input).replace(
    /[!'()*]/g,
    (ch) => `%${ch.charCodeAt(0).toString(16).toUpperCase()}`,
  );
}

function formatAmzDate(date: Date): { amzDate: string; dateStamp: string } {
  const iso = date.toISOString().replace(/[:-]|\.\d{3}/g, '');
  return { amzDate: iso, dateStamp: iso.slice(0, 8) };
}

async function createPresignedUrl(params: {
  method: 'PUT' | 'GET';
  endpoint: string;
  region: string;
  bucket: string;
  objectKey: string;
  accessKeyId: string;
  secretAccessKey: string;
  expiresSeconds: number;
}): Promise<string> {
  const endpointUrl = new URL(params.endpoint.replace(/\/+$/, ''));
  const host = endpointUrl.host;
  const encodedKey = params.objectKey.split('/').map(encodeRfc3986).join('/');
  const canonicalUri = `/${encodeRfc3986(params.bucket)}/${encodedKey}`;

  const { amzDate, dateStamp } = formatAmzDate(new Date());
  const credentialScope = `${dateStamp}/${params.region}/s3/aws4_request`;

  const queryParams: Record<string, string> = {
    'X-Amz-Algorithm': 'AWS4-HMAC-SHA256',
    'X-Amz-Credential': `${params.accessKeyId}/${credentialScope}`,
    'X-Amz-Date': amzDate,
    'X-Amz-Expires': String(params.expiresSeconds),
    'X-Amz-SignedHeaders': 'host',
  };

  const canonicalQueryString = Object.keys(queryParams)
    .sort()
    .map((k) => `${encodeRfc3986(k)}=${encodeRfc3986(queryParams[k])}`)
    .join('&');

  const canonicalRequest = [
    params.method,
    canonicalUri,
    canonicalQueryString,
    `host:${host}\n`,
    'host',
    'UNSIGNED-PAYLOAD',
  ].join('\n');

  const canonicalRequestHash = toHex(
    await crypto.subtle.digest('SHA-256', encoder.encode(canonicalRequest)),
  );

  const stringToSign = [
    'AWS4-HMAC-SHA256',
    amzDate,
    credentialScope,
    canonicalRequestHash,
  ].join('\n');

  const kDate = await hmacSha256(encoder.encode(`AWS4${params.secretAccessKey}`), dateStamp);
  const kRegion = await hmacSha256(kDate, params.region);
  const kService = await hmacSha256(kRegion, 's3');
  const kSigning = await hmacSha256(kService, 'aws4_request');
  const signature = toHex(await hmacSha256(kSigning, stringToSign));

  return `${endpointUrl.origin}${canonicalUri}?${canonicalQueryString}&X-Amz-Signature=${signature}`;
}

// ---------- Edge Function Entrypoint ----------

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: CORS_HEADERS });
  }
  if (req.method !== 'POST') {
    return jsonResponse(405, { error: 'method_not_allowed' });
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY');
  const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  const b2KeyId = Deno.env.get('B2_KEY_ID');
  const b2AppKey = Deno.env.get('B2_APPLICATION_KEY');
  const b2Endpoint = Deno.env.get('B2_ENDPOINT');
  const b2Region = Deno.env.get('B2_REGION');
  const idsBucket = Deno.env.get('B2_IDS_BUCKET') ?? 'five-star-ids';
  const filesBucket = Deno.env.get('B2_FILES_BUCKET') ?? 'five-star-files';

  if (
    !supabaseUrl ||
    !supabaseAnonKey ||
    !supabaseServiceKey ||
    !b2KeyId ||
    !b2AppKey ||
    !b2Endpoint ||
    !b2Region
  ) {
    return jsonResponse(500, { error: 'server_not_configured' });
  }

  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return jsonResponse(401, { error: 'unauthorized' });
  }

  const userClient = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: userData, error: authError } = await userClient.auth.getUser();
  if (authError || !userData.user) {
    return jsonResponse(401, { error: 'unauthorized' });
  }

  const adminClient = createClient(supabaseUrl, supabaseServiceKey);
  const { data: employee } = await adminClient
    .from('employees')
    .select('id, org_id, branch_id, role_id, is_active, archived_at')
    .eq('auth_user_id', userData.user.id)
    .eq('is_active', true)
    .is('archived_at', null)
    .maybeSingle();

  if (!employee) {
    return jsonResponse(403, { error: 'forbidden' });
  }

  let body: PresignRequest;
  try {
    body = await req.json();
  } catch {
    return jsonResponse(400, { error: 'invalid_json' });
  }

  const action = body.action;
  const ownerType = body.owner_type?.trim() ?? '';
  const purpose = body.purpose?.trim() ?? '';
  const storagePath = body.storage_path?.trim() ?? '';
  const branchId = body.branch_id ?? null;

  if (action !== 'upload' && action !== 'download') {
    return jsonResponse(400, { error: 'invalid_action' });
  }
  if (!ownerType || !purpose || !isSafeRelativePath(storagePath, employee.org_id)) {
    return jsonResponse(400, { error: 'invalid_storage_path' });
  }

  // Enforce exact permissions matching 0002_rls_and_storage.sql attachments_read.
  const isEmployeeId = ownerType === 'employee';
  const isCustomerId = ownerType === 'customer' && CUSTOMER_ID_PURPOSES.has(purpose);
  let bucket = filesBucket;

  if (isEmployeeId) {
    bucket = idsBucket;
    const allowed = await hasPermission(
      adminClient,
      employee.org_id,
      employee.id,
      employee.role_id,
      'can_manage_employees',
    );
    if (!allowed) return jsonResponse(403, { error: 'forbidden' });
  } else if (isCustomerId) {
    bucket = idsBucket;
    const allowed = await hasPermission(
      adminClient,
      employee.org_id,
      employee.id,
      employee.role_id,
      'can_view_customer_ids',
    );
    if (!allowed) return jsonResponse(403, { error: 'forbidden' });
  } else if (branchId !== null && branchId !== employee.branch_id) {
    const canAll = await hasPermission(
      adminClient,
      employee.org_id,
      employee.id,
      employee.role_id,
      'can_view_all_branches',
    );
    if (!canAll) return jsonResponse(403, { error: 'forbidden' });
  }

  const method = action === 'upload' ? 'PUT' : 'GET';
  const url = await createPresignedUrl({
    method,
    endpoint: b2Endpoint,
    region: b2Region,
    bucket,
    objectKey: storagePath,
    accessKeyId: b2KeyId,
    secretAccessKey: b2AppKey,
    expiresSeconds: PRESIGN_EXPIRES_SECONDS,
  });

  return jsonResponse(200, {
    url,
    method,
    bucket,
    storage_path: storagePath,
    expires_in: PRESIGN_EXPIRES_SECONDS,
  });
});
