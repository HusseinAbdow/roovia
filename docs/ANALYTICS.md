# Analytics

Roovia Analytics Phase 1 now exists as a read-only foundation that computes analytics from the current Firestore source of truth.

Current source data:

- `house_expenses`
- `house_expenses/{expenseId}/participants`
- `houses`
- `users`

Current implementation:

- analytics values are derived in `AnalyticsService`
- no analytics collections or rollups are written
- no Cloud Function aggregation exists
- no analytics dashboard UI has been built yet

This layer is intentionally small so the UI can depend on `AnalyticsService` now and later switch to a Cloud Function-backed analytics API without rewriting the presentation layer.