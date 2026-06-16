import type { ClaimedBooking } from "./send_booking_reminders_data.ts";

export interface SendResult {
  delivered: boolean;
  invalidPlayerId: boolean;
}

export async function sendReminder(
  playerId: string,
  booking: ClaimedBooking,
): Promise<SendResult> {
  const appId = requiredEnv("ONESIGNAL_APP_ID");
  const restApiKey = requiredAnyEnv([
    "ONESIGNAL_REST_API_KEY",
    "ONESIGNAL_API_KEY",
  ]);
  const scheduleLabel = buildScheduleLabel(booking);
  const response = await fetch("https://api.onesignal.com/notifications", {
    method: "POST",
    headers: {
      Authorization: `Key ${restApiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      app_id: appId,
      target_channel: "push",
      include_subscription_ids: [playerId],
      headings: { en: "Car Wash Reminder" },
      contents: {
        en: scheduleLabel.length === 0
          ? "Your car wash is scheduled in 1 hour."
          : `Your car wash is scheduled in 1 hour at ${scheduleLabel}.`,
      },
      data: {
        booking_id: booking.id,
        notification_type: "service_reminder",
        screen: "tracking",
        scheduled_at: booking.scheduled_at ?? "",
      },
    }),
  });

  const details = await readJsonSafely(response);
  if (response.ok) {
    return {
      delivered: hasAcceptedNotification(details),
      invalidPlayerId: false,
    };
  }

  console.error(
    `Reminder send failed for booking ${booking.id} and player ${maskPlayerId(playerId)}:`,
    details,
  );
  return {
    delivered: false,
    invalidPlayerId: isInvalidPlayerIdError(details),
  };
}

function buildScheduleLabel(booking: ClaimedBooking): string {
  if (booking.schedule != null && booking.schedule.trim().length > 0) {
    return booking.schedule.trim();
  }
  if (booking.scheduled_at == null) {
    return "";
  }

  const scheduledAt = new Date(booking.scheduled_at);
  return scheduledAt.toLocaleString("en-US", {
    month: "short",
    day: "numeric",
    hour: "numeric",
    minute: "2-digit",
  });
}

function requiredEnv(key: string): string {
  const value = Deno.env.get(key)?.trim() ?? "";
  if (value.length === 0) {
    throw new Error(`Missing required OneSignal secret: ${key}`);
  }
  return value;
}

function requiredAnyEnv(keys: string[]): string {
  for (const key of keys) {
    const value = Deno.env.get(key)?.trim() ?? "";
    if (value.length > 0) {
      return value;
    }
  }

  throw new Error(
    `Missing required OneSignal secret. Set one of: ${keys.join(", ")}`,
  );
}

async function readJsonSafely(response: Response): Promise<unknown> {
  const text = await response.text();
  if (text.length === 0) {
    return {};
  }

  try {
    return JSON.parse(text);
  } catch (_) {
    return { raw: text };
  }
}

function hasAcceptedNotification(details: unknown): boolean {
  if (typeof details !== "object" || details == null || Array.isArray(details)) {
    return false;
  }
  const record = details as Record<string, unknown>;
  return typeof record.id === "string" && record.id.trim().length > 0;
}

function isInvalidPlayerIdError(details: unknown): boolean {
  const normalized = JSON.stringify(details).toLowerCase();
  return normalized.includes("invalid_player_ids") ||
    normalized.includes("invalid_subscription_ids") ||
    normalized.includes("include_player_ids") ||
    normalized.includes("include_subscription_ids") ||
    normalized.includes("subscription id") ||
    normalized.includes("player id") ||
    normalized.includes("all included players are not subscribed");
}

function maskPlayerId(playerId: string): string {
  if (playerId.length <= 12) {
    return playerId;
  }
  return `${playerId.slice(0, 6)}...${playerId.slice(-6)}`;
}
