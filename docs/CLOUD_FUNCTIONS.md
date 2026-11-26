# Cloud Functions

Roovia uses Cloud Functions for notification relay and scheduled reminder automation.

## `sendPushOnHouseChatMessage`

Triggered on create in `house_chats/{houseId}/messages/{messageId}`.

Current behavior:

- loads the house members from `houses/{houseId}`
- excludes the sender
- sends an FCM push to the remaining members
- uses the stored `users/{uid}.fcmToken`

## `sendPushOnUserNotification`

Triggered on create in `user_notifications/{userId}/notifications/{notifId}`.

Current behavior:

- treats Firestore notification documents as the canonical in-app record
- reads the recipient token from `users/{uid}.fcmToken`
- sends a high-priority FCM message
- writes `pushSentAt` and `pushMessageId` back to the notification document
- clears invalid tokens when Firebase reports them as unusable

## `processBillReminders`

Scheduled to run every hour in UTC.

Current behavior:

- scans `house_expenses` documents with a due date within the next three days
- processes reminder windows for due-soon, due-tomorrow, and overdue cases
- keeps reminder automation server-side instead of relying on client timers

## Why this exists

The client writes the primary Firestore records, but Cloud Functions keep push delivery and reminder scheduling reliable even when the app is closed or a device is offline.