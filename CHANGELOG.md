# Changes

## Unreleased

- `flow.mjs`: an order line with the value zero, an item free of charge, is accepted. This is the fix from app-document-studio.

## 0.1.0

Allocate document quantities. Check remaining quantity for each source and line before posting. The caller owns locking, persistence and authorization.
