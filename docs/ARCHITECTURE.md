# Architecture

Roovia is organized around a thin Flutter UI and a service-first Firebase architecture.

## Layers

- Flutter screens own presentation and navigation only.
- Services own Firestore, Auth, Storage, and Messaging access.
- Models normalize Firestore documents into typed Dart objects.
- Cloud Functions handle cross-user fan-out and scheduled automation.
- Firestore and Storage rules enforce the access model.

## App bootstrap

- [lib/main.dart](../lib/main.dart) initializes Firebase, registers the background FCM handler, fetches the initial notification payload, and passes tap handling into the app shell.
- The app starts at login and moves into the main shell after authentication.
- Notification taps can deep-link into expense details or house chat depending on payload contents.

## Navigation shell

- [lib/screens/main_screen.dart](../lib/screens/main_screen.dart) is the primary authenticated shell.
- The bottom navigation currently exposes Home, Search, Alerts, and Profile.
- The center action opens house creation.

## Folder responsibilities

- `lib/constants/`: shared constants such as location data.
- `lib/models/`: Firestore-backed data classes.
- `lib/screens/`: UI surfaces and route entry points.
- `lib/services/`: business logic and Firebase integration.
- `functions/`: Cloud Functions for notifications and reminders.
- `docs/`: architecture, workflow, and handover documentation.

## Current UI surfaces

- `HouseDashboardScreen` is the active house overview.
- `SearchScreen` handles discoverable house search and invite-code joining.
- `AlertsScreen` is the active in-app notification inbox.
- `ProfileScreen` manages user profile display, editing, and sign-out.
- `NotificationsScreen`, `FeedScreen`, and `ChatInboxScreen` are not the primary production surfaces today.

## Analytics foundation

- Analytics Phase 1 is read-only and service-led.
- The current UI should depend on `AnalyticsService` rather than querying Firestore directly.
- The analytics layer reads existing house, expense, participant, and user data only.
- No analytics rollup collections or aggregation documents are part of the current architecture.

## Current technical shape

- Firestore uses subcollections for chat messages, participants, and per-user notifications.
- Notification IDs are deterministic to reduce duplicate writes.
- Legacy reads are tolerated where older records still exist.
- Storage paths are explicit and scoped by feature so cleanup and rules stay simple.