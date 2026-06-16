import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import {
  claimDueBookings,
  clearPlayerId,
  createSupabaseClient,
  envNumber,
  fetchPlayersByUser,
  jsonResponse,
  markReminderSent,
  releaseReminderClaim,
} from "./send_booking_reminders_data.ts";
import { sendReminder } from "./send_booking_reminders_onesignal.ts";

const supabase = createSupabaseClient();

serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok");
  }

  if (req.method !== "GET" && req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed." }, 405);
  }

  try {
    const now = new Date();
    const leadMinutes = envNumber("BOOKING_REMINDER_LEAD_MINUTES", 60);
    const windowMinutes = envNumber("BOOKING_REMINDER_WINDOW_MINUTES", 5);
    const windowStart = new Date(now.getTime());
    const windowEnd = new Date(now.getTime() + leadMinutes * 60_000);
    const claimedBookings = await claimDueBookings(
      supabase,
      windowStart,
      windowEnd,
      now,
    );

    if (claimedBookings.length === 0) {
      return jsonResponse(
        {
          success: true,
          claimed: 0,
          sent: 0,
          released: 0,
          deactivated_players: 0,
          lead_minutes: leadMinutes,
          window_minutes: windowMinutes,
          window_start: windowStart.toISOString(),
          window_end: windowEnd.toISOString(),
        },
        200,
      );
    }

    const playerMap = await fetchPlayersByUser(supabase, claimedBookings);
    let sentCount = 0;
    let releasedCount = 0;
    let deactivatedPlayers = 0;

    for (const booking of claimedBookings) {
      const playerId = playerMap.get(booking.user_id) ?? "";
      if (playerId.length === 0) {
        await releaseReminderClaim(supabase, booking.id);
        releasedCount += 1;
        continue;
      }

      const result = await sendReminder(playerId, booking);
      if (result.invalidPlayerId) {
        await clearPlayerId(supabase, booking.user_id, playerId);
        deactivatedPlayers += 1;
      }

      if (result.delivered) {
        await markReminderSent(supabase, booking.id, now);
        sentCount += 1;
      } else {
        await releaseReminderClaim(supabase, booking.id);
        releasedCount += 1;
      }
    }

    return jsonResponse(
      {
        success: true,
        claimed: claimedBookings.length,
        sent: sentCount,
        released: releasedCount,
        deactivated_players: deactivatedPlayers,
        lead_minutes: leadMinutes,
        window_minutes: windowMinutes,
        window_start: windowStart.toISOString(),
        window_end: windowEnd.toISOString(),
      },
      200,
    );

  } catch (error) {
    const message = error instanceof Error
      ? error.message
      : "Unknown reminder error.";
    return jsonResponse({ error: message }, 500);
  }
});
