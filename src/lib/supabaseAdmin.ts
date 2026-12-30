import { createClient } from '@supabase/supabase-js';

// Server-only client for admin writes and uploads. It bypasses RLS, so import it
// only from /admin pages, never from public pages or client scripts.
//
// There is no fallback to the anon key: with public writes closed, that key makes
// writes fail, so a wrong setup has to be obvious instead of losing edits.
const url = import.meta.env.SUPABASE_URL;
const key = import.meta.env.SUPABASE_SERVICE_ROLE_KEY;

if (!url || !key) {
  throw new Error('Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY environment variables');
}

if (!isServerKey(key)) {
  throw new Error('SUPABASE_SERVICE_ROLE_KEY is not a service role / secret key');
}

/** Accepts new-style secret keys and legacy JWT keys whose role is service_role. */
function isServerKey(value: string): boolean {
  if (value.startsWith('sb_secret_')) return true;
  try {
    const payload = JSON.parse(Buffer.from(value.split('.')[1], 'base64url').toString());
    return payload.role === 'service_role';
  } catch {
    return false;
  }
}

export const supabaseAdmin = createClient(url, key, {
  auth: { persistSession: false, autoRefreshToken: false },
});
