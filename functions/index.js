const axios = require("axios");
const admin = require("firebase-admin");
const { onSchedule } = require("firebase-functions/v2/scheduler");

if (admin.apps.length === 0) {
  admin.initializeApp();
}

const db = admin.firestore();

exports.sendBookingReminders = onSchedule(
  { schedule: "every 10 minutes", timeZone: "UTC" },
  async () => {
    const appId = getRequiredEnv("ONESIGNAL_APP_ID");
    const apiKey = getRequiredEnvFallback([
      "ONESIGNAL_REST_API_KEY",
      "ONESIGNAL_API_KEY",
    ]);
    const now = admin.firestore.Timestamp.now();
    const oneHourLater = admin.firestore.Timestamp.fromDate(
      new Date(now.toDate().getTime() + 60 * 60 * 1000),
    );

    console.log(
      `[sendBookingReminders] Starting run at ${now.toDate().toISOString()}.`,
    );
    console.log(
      "[sendBookingReminders] Query window:",
      now.toDate().toISOString(),
      "to",
      oneHourLater.toDate().toISOString(),
    );

    // Firestore cannot express "notified is false or missing" in one query,
    // so this fetches the booking time window and filters notified docs below.
    const snapshot = await db
      .collection("bookings")
      .where("bookingTime", ">", now)
      .where("bookingTime", "<=", oneHourLater)
      .orderBy("bookingTime", "asc")
      .get();

    if (snapshot.empty) {
      console.log("[sendBookingReminders] No upcoming bookings found.");
      return null;
    }

    const summary = {
      fetched: snapshot.size,
      eligible: 0,
      sent: 0,
      skippedNotified: 0,
      skippedMissingPlayerId: 0,
      failed: 0,
    };

    for (const doc of snapshot.docs) {
      const booking = doc.data();
      const bookingId = doc.id;
      const bookingTime = booking.bookingTime?.toDate?.().toISOString?.() ??
        "unknown";
      const userId = typeof booking.userId === "string"
        ? booking.userId
        : "unknown";

      if (booking.notified === true) {
        summary.skippedNotified += 1;
        console.log(
          `[sendBookingReminders] Skipping booking ${bookingId} because it is already notified.`,
        );
        continue;
      }

      const playerId = typeof booking.oneSignalPlayerId === "string"
        ? booking.oneSignalPlayerId.trim()
        : "";

      if (playerId.length === 0) {
        summary.skippedMissingPlayerId += 1;
        console.warn(
          `[sendBookingReminders] Skipping booking ${bookingId} for user ${userId} because oneSignalPlayerId is missing.`,
        );
        continue;
      }

      summary.eligible += 1;
      console.log(
        `[sendBookingReminders] Sending reminder for booking ${bookingId} at ${bookingTime} to player ${maskPlayerId(playerId)}.`,
      );

      try {
        const notificationId = await sendOneSignalNotification({
          appId,
          apiKey,
          playerId,
        });

        await doc.ref.update({ notified: true });
        summary.sent += 1;
        console.log(
          `[sendBookingReminders] Sent notification ${notificationId} for booking ${bookingId} and marked it as notified.`,
        );
      } catch (error) {
        summary.failed += 1;
        console.error(
          `[sendBookingReminders] Failed to process booking ${bookingId}: ${formatError(error)}`,
        );
      }
    }

    console.log("[sendBookingReminders] Run summary:", summary);
    return null;
  },
);

/// Sends a OneSignal push notification to one booking recipient.
async function sendOneSignalNotification({ appId, apiKey, playerId }) {
  const response = await axios.post(
    "https://api.onesignal.com/notifications",
    {
      app_id: appId,
      target_channel: "push",
      include_subscription_ids: [playerId],
      headings: {
        en: "Booking Reminder",
      },
      contents: {
        en: "Your booking is in less than 1 hour. Please get ready!",
      },
    },
    {
      headers: {
        Authorization: `Key ${apiKey}`,
        "Content-Type": "application/json",
      },
      timeout: 30000,
    },
  );

  const notificationId = response?.data?.id;
  if (typeof notificationId !== "string" || notificationId.trim().length === 0) {
    throw new Error(
      `OneSignal did not return a notification id. Response: ${JSON.stringify(response.data)}`,
    );
  }

  return notificationId;
}

/// Reads a required environment variable.
function getRequiredEnv(name) {
  const value = process.env[name]?.trim();
  if (!value) {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

/// Reads the first configured environment variable from a list.
function getRequiredEnvFallback(names) {
  for (const name of names) {
    const value = process.env[name]?.trim();
    if (value) {
      return value;
    }
  }

  throw new Error(
    `Missing required environment variable. Set one of: ${names.join(", ")}`,
  );
}

/// Formats runtime and HTTP errors for logs.
function formatError(error) {
  if (axios.isAxiosError(error)) {
    const status = error.response?.status ?? "unknown";
    const body = JSON.stringify(error.response?.data ?? {});
    return `OneSignal request failed with status ${status}. Body: ${body}`;
  }

  if (error instanceof Error) {
    return error.message;
  }

  return String(error);
}

/// Masks the player identifier so logs stay readable.
function maskPlayerId(playerId) {
  if (playerId.length <= 12) {
    return playerId;
  }

  return `${playerId.slice(0, 6)}...${playerId.slice(-6)}`;
}
