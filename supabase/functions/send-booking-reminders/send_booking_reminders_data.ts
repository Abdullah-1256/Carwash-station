import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.4";

export interface ClaimedBooking {
  id: string;
  user_id: string;
  schedule: string | null;
  address: string | null;
  status: string | null;
  scheduled_at: string | null;
}

export function createSupabaseClient() {
  const supabaseUrl = Deno.env.get("SUPABASE_URL")?.trim() ?? "";
  const serviceRoleKey =
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")?.trim() ?? "";
  if (supabaseUrl.length === 0 || serviceRoleKey.length === 0) {
    throw new Error(
      "Missing Supabase service credentials for send-booking-reminders.",
    );
  }

  return createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
}

export async function claimDueBookings(
  supabase: ReturnType<typeof createSupabaseClient>,
  windowStart: Date,
  windowEnd: Date,
  now: Date,
): Promise<ClaimedBooking[]> {
  const { data, error } = await supabase.rpc("claim_due_booking_reminders", {
    p_window_start: windowStart.toISOString(),
    p_window_end: windowEnd.toISOString(),
    p_claimed_at: now.toISOString(),
    p_limit: 100,
  });
  if (error != null) {
    throw new Error(`Unable to claim due booking reminders: ${error.message}`);
  }
  return Array.isArray(data) ? (data as ClaimedBooking[]) : [];
}

export async function fetchPlayersByUser(
  supabase: ReturnType<typeof createSupabaseClient>,
  bookings: ClaimedBooking[],
): Promise<Map<string, string>> {
  const userIds = [...new Set(bookings.map((booking) => booking.user_id))];
  if (userIds.length === 0) {
    return new Map<string, string>();
  }

  const players = await Promise.all(
    userIds.map(async (userId): Promise<[string, string]> => {
      const { data, error } = await supabase.auth.admin.getUserById(userId);
      if (error != null) {
        throw new Error(`Unable to load auth user metadata: ${error.message}`);
      }
      return [userId, readPlayerId(data.user?.user_metadata)];
    }),
  );

  return players.reduce(
    (
      map: Map<string, string>,
      [userId, playerId]: [string, string],
    ): Map<string, string> => {
      if (playerId.length > 0) {
        map.set(userId, playerId);
      }
      return map;
    },
    new Map<string, string>(),
  );
}

export async function markReminderSent(
  supabase: ReturnType<typeof createSupabaseClient>,
  bookingId: string,
  now: Date,
): Promise<void> {
  const { error } = await supabase
    .from("bookings")
    .update({
      notification_sent: true,
      notification_sent_at: now.toISOString(),
      notification_claimed_at: null,
    })
    .eq("id", bookingId);
  if (error != null) {
    throw new Error(`Unable to mark booking reminder sent: ${error.message}`);
  }
}

export async function releaseReminderClaim(
  supabase: ReturnType<typeof createSupabaseClient>,
  bookingId: string,
): Promise<void> {
  const { error } = await supabase
    .from("bookings")
    .update({ notification_claimed_at: null })
    .eq("id", bookingId);
  if (error != null) {
    throw new Error(`Unable to release booking reminder claim: ${error.message}`);
  }
}

export async function clearPlayerId(
  supabase: ReturnType<typeof createSupabaseClient>,
  userId: string,
  playerId: string,
): Promise<void> {
  const { data, error } = await supabase.auth.admin.getUserById(userId);
  if (error != null) {
    throw new Error(`Unable to load auth user metadata: ${error.message}`);
  }

  const metadata = { ...(data.user?.user_metadata ?? {}) };
  const storedPlayerId = readPlayerId(metadata);
  if (storedPlayerId.length === 0 || storedPlayerId !== playerId) {
    return;
  }

  metadata.onesignal_player_id = "";
  const { error: updateError } = await supabase.auth.admin.updateUserById(
    userId,
    { user_metadata: metadata },
  );
  if (updateError != null) {
    throw new Error(
      `Unable to clear invalid OneSignal player ID: ${updateError.message}`,
    );
  }
}

export function envNumber(key: string, fallback: number): number {
  const rawValue = Deno.env.get(key)?.trim() ?? "";
  const parsed = Number.parseInt(rawValue, 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

export function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

function readPlayerId(
  metadata: Record<string, unknown> | null | undefined,
): string {
  const rawValue = metadata?.onesignal_player_id;
  return typeof rawValue === "string" ? rawValue.trim() : "";
}
