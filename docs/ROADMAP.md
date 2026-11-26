# Roadmap

This roadmap reflects future priorities only. It should not repeat current implementation details.

## Near-term priorities

- analytics Phase 1 foundation in progress
- dashboard UI not started yet
- finish the analytics-oriented house dashboard work
- replace placeholder surfaces such as the members entry point
- turn the notification placeholder into a real inbox experience if it becomes a product priority
- decide whether a true feed surface is needed or whether the current alert and house views are enough

## Operational follow-up

- close the house-deletion gap so dependent collections and storage objects are handled more completely
- tighten cross-platform Firebase configuration for remaining desktop and web targets
- decide whether profile bio should become a first-class modeled field or remain out of scope
- review whether reminder windows and expense metadata need additional indexing as data volume grows

## Long-term direction

- keep the house-management model scalable enough for larger communities
- preserve backward compatibility for old Firestore records while migrating safely
- add new Firebase features only when the product need is clear and the cost impact is understood