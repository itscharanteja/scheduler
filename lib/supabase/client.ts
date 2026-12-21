import { createBrowserClient } from "@supabase/auth-helpers-nextjs";
import { createClient, type SupabaseClient } from "@supabase/supabase-js";

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL?.trim();
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY?.trim();

if (
  typeof process !== "undefined" &&
  process.env.NODE_ENV === "development" &&
  (!supabaseUrl || !supabaseAnonKey)
) {
  console.warn(
    "[supabase] Add NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to .env.local (copy from .env.example), then restart the dev server."
  );
}

// On the server there is no browser session, so this client used to run as the
// anonymous role and relied on wide-open `anon` policies. Server code (API routes)
// authenticates the caller itself (lib/api-auth.ts), so it uses the service role
// and the database can refuse anonymous access (migration 023). In the browser the
// client keeps the signed-in user's token and is subject to RLS as before.
const serverServiceKey =
  typeof window === "undefined" ? process.env.SUPABASE_SERVICE_ROLE_KEY?.trim() : undefined;

export const supabaseClient: SupabaseClient | undefined =
  supabaseUrl && supabaseAnonKey
    ? serverServiceKey
      ? createClient(supabaseUrl, serverServiceKey, {
          auth: { persistSession: false, autoRefreshToken: false },
        })
      : createBrowserClient(supabaseUrl, supabaseAnonKey)
    : undefined;

/** True when NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY are set. */
export const isSupabaseConfigured = Boolean(supabaseClient);

export function normalizeSupabaseError(error: unknown, operation: string): Error {
  if (
    error instanceof Error &&
    (error.name === "AbortError" ||
      error.name === "TimeoutError" ||
      /abort|timeout/i.test(error.message))
  ) {
    const err = new Error(
      `[supabase:${operation}] Query aborted or timed out: ${error.message}`
    );
    err.name = "AbortError";
    return err;
  }
  if (
    error instanceof Error &&
    (/Failed to fetch/i.test(error.message) || error.name === "NetworkError")
  ) {
    const err = new Error(
      `[supabase:${operation}] Network error: unable to reach Supabase. Check internet, VPN/firewall, and that your Supabase project is active.`
    );
    err.name = "NetworkError";
    return err;
  }
  if (error instanceof Error) return error;
  return new Error(`[supabase:${operation}] Unknown error.`);
}

export function requireClient(): SupabaseClient {
  if (!supabaseClient) {
    throw new Error(
      "Supabase client is not configured. Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY."
    );
  }
  return supabaseClient;
}
