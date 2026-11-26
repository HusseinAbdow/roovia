# Services

Roovia keeps business logic in services so screens stay thin and Firebase access stays centralized.

## AuthService

[lib/services/auth_service.dart](../lib/services/auth_service.dart) handles sign-up, sign-in, and sign-out.

It creates the user profile document during sign-up, generates a unique username from the email prefix when needed, and backfills a profile record on sign-in when an old account is missing one.

## UserService

[lib/services/user_service.dart](../lib/services/user_service.dart) manages profile editing and avatar uploads.

It validates username format, ensures uniqueness, uploads profile images to Firebase Storage, stores the download URL plus storage path, and deletes replaced avatars when possible.

## HouseService

[lib/services/house_service.dart](../lib/services/house_service.dart) owns house creation, discovery, invite-code joining, join requests, monthly cost updates, membership reads, and unread chat metadata.

It also normalizes older house documents so legacy field names remain readable.

## ChatService

[lib/services/chat_service.dart](../lib/services/chat_service.dart) sends house chat messages, streams messages, and records last-seen metadata for unread counts.

## ExpenseService

[lib/services/expense_service.dart](../lib/services/expense_service.dart) owns bill creation, per-participant settlement records, payment proof uploads, proof review, and notification creation around expense lifecycle events.

## FcmService

[lib/services/fcm_service.dart](../lib/services/fcm_service.dart) initializes local notifications, requests notification permission, stores the FCM token on the signed-in user, and shows local notifications when remote messages arrive.

## AnalyticsService

[lib/services/analytics_service.dart](../lib/services/analytics_service.dart) computes analytics from existing Firestore data only.

It reads houses, expenses, participant subcollections, and users to derive monthly spending, category breakdowns, paid-vs-pending statistics, outstanding balance, member contribution summaries, and completion rate.

## Service boundary rule

If a feature changes Firestore, Storage, Auth, or Messaging behavior, the first implementation should go into the matching service before any screen logic is added.