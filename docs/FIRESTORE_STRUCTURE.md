# Firestore Structure

This document describes the current Firestore and Firebase Storage layout used by Roovia.

## Firestore collections

| Path | Purpose | Notes |
| --- | --- | --- |
| `users/{uid}` | Authenticated user profile, username, avatar, and push token | Written by the owner; read by signed-in users |
| `houses/{houseId}` | House identity, membership, location, invite code, and monthly totals | Leader-owned; membership is stored as a list of user IDs |
| `join_requests/{requestId}` | Join request lifecycle for a user and a house | Requester and house leader can read it |
| `house_chats/{houseId}/messages/{messageId}` | House chat messages | Used by the active group chat screen and push relay |
| `house_user_meta/{houseId_userId}` | Per-user chat metadata such as `lastSeenAt` | Used for unread counts |
| `house_expenses/{expenseId}` | Shared bill record and settlement state | Contains the house ID, totals, status, and reminder metadata |
| `house_expenses/{expenseId}/participants/{userId}` | Per-user bill state and proof metadata | Tracks `status`, proof revision, proof note, and review state |
| `user_notifications/{uid}/notifications/{nid}` | Canonical in-app notification feed | Used for unread counts and FCM relay |

## Common document fields

### `users/{uid}`

- `uid`
- `name`
- `email`
- `username`
- `profileImageUrl`
- `profileImageStoragePath`
- `fcmToken`
- `fcmTokenUpdatedAt`
- `rating` is present in the model as a future-facing field

### `houses/{houseId}`

- `houseId`
- `name`
- `chatName`
- `leaderId`
- `members`
- `inviteCode`
- `discoverable`
- `city`
- `district`
- `address`
- `rentTotal`
- `electricityTotal`
- `waterTotal`
- `internetTotal`
- `maxMembers`
- `description`
- `createdAt`

### `house_expenses/{expenseId}`

- `houseId`
- `category`
- `title`
- `description`
- `dueDate`
- `reference`
- `totalAmount`
- `perPersonAmount`
- `createdBy`
- `createdAt`
- `status`
- `reminderEnabled`
- `reminderCount`
- `overdueReminderCount`
- `lastReminderAt`
- `lastReminderSentAt`

### `house_expenses/{expenseId}/participants/{userId}`

- `userId`
- `amountOwed`
- `status`
- `confirmedAt`
- `paidAt`
- `paymentProofStatus`
- `paymentProofRevision`
- `paymentProofNote`
- `paymentProofs`
- `paymentProofSubmittedAt`
- `paymentProofReviewedAt`
- `paymentProofReviewReason`

### `user_notifications/{uid}/notifications/{nid}`

- `title`
- `body`
- `details`
- `createdAt`
- `read`
- `type`
- `houseId`
- `expenseId`
- `fromUserId`
- `billTitle`
- `billAmount`
- notification-specific proof or reminder metadata when needed

## Firebase Storage

Roovia currently uses these feature-scoped paths:

- `users/{uid}/profile/...` for profile avatars
- `profile_images/{uid}/...` for legacy avatar compatibility
- `bills/{billId}/payments/{userId}/proofs/...` for payment proof files
- `house_images/{houseId}/...` exists in rules as future scaffolding and is not a backed production feature

## Data rules

- Reads are generally signed-in only.
- House membership and leader checks are enforced in rules and repeated in services where needed.
- Notification documents are the canonical in-app record and also drive FCM fan-out.
- Legacy fields are accepted in readers when older documents still exist.