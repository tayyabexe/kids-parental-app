# Core progress log (Agent 2)

## 2026-12-26: Step 1, service contract
- Added `lib/core/services/` (interfaces, models, Riverpod providers), in-memory fakes in `lib/core/services/fakes/`, `lib/core/native/native_bridge.dart` (Dart side of the Kotlin bridge) and `docs/SERVICE_CONTRACT.md`.
- PIN: 4 to 6 digits, PBKDF2-HMAC-SHA256 (120k iterations, own SHA-256 so it runs fast; checked against RFC 7914 vectors), legacy hash upgrade, cooldown with monotonic clock, onboarding flag, parent session with auto re-lock, `appEntryProvider` for the router.
- All non-auth providers are still backed by fakes. Real implementations follow.
- For Agent 1: import `package:kids_cartoon_hub/core/services/services.dart`. The current `pin_gate_dialog.dart` calls `parentSecurityServiceProvider.verifyPin` directly; switch it to `authNotifierProvider.notifier.verifyPin` so the parent session unlocks.
