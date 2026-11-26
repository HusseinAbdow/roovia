# Notification System

Roovia uses a two-layer notification model.

## Canonical in-app layer

The canonical record is the Firestore notification document in `user_notifications/{uid}/notifications/{nid}`.

Current properties:

- documents are written by the client for expense and payment events
- alerts are read from Firestore in the app
- unread state is stored on the notification document itself
- notification IDs are deterministic to avoid duplicate fan-out

## Push delivery layer

`FcmService` stores the signed-in user’s token in `users/{uid}.fcmToken`.

Cloud Functions then relay Firestore notifications or chat messages to FCM using that token.

## Local notification layer

The app also shows local notifications for foreground and background delivery.

Current behavior:

- requests notification permission
- sets up a dedicated Android notification channel
- reuses the local notification plugin for foreground and background messages
- routes tap payloads back into the app for expense detail or chat navigation

## Current sources of alerts

- bill creation
- payment proof submission
- payment proof approval or rejection
- bill settlement
- chat messages
- scheduled bill reminders from Cloud Functions

## Important rule

Never treat FCM as the only source of truth. The Firestore notification document is the record that the app can render, count, mark read, and replay.