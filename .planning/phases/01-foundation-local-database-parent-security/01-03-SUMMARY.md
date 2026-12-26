# Plan Summary: 01-03 Parent PIN Security

## Executive Summary

Plan 01-03 is verified and finished. The parent PIN is set up with confirmation, stored only as a salted PBKDF2 hash in Keystore-backed secure storage, checked through `AuthNotifier`, and protected by a progressive cooldown. Two deliberate changes from the plan text, both required by REQUIREMENTS.md: the PIN is 4 to 6 digits (AUTH-01) instead of exactly 4, and the hash is PBKDF2-HMAC-SHA256 instead of a single SHA-256 (AUTH-02).

## Verification against the plan

| Plan item | Result |
|---|---|
| Confirmed PIN + recovery hint at setup | Done. `setupPin(pin, hint)`; the confirmation step lives in the setup screen. |
| Hash with per-device random salt, stored in `flutter_secure_storage` (EncryptedSharedPreferences) | Done, upgraded: PBKDF2-HMAC-SHA256, 120,000 iterations, 16-byte random salt, stored as `pbkdf2-sha256$iter$salt$hash` (version tag). Runs in a background isolate. Our own SHA-256 core keeps it under ~1 s on low-end phones; verified against RFC 7914 vectors. |
| Legacy hashes | The first build's salted SHA-256 hash still verifies and is replaced with PBKDF2 on the next correct entry. |
| 5 failures → 30 s lockout, doubling | Done, capped at 15 minutes. Within one boot the countdown uses `SystemClock.elapsedRealtime()` (via the native bridge) so moving the wall clock forward does not shorten it; after a reboot the wall clock is used but never beyond the cooldown's own length. |
| Hint after 3 failures | Done (`showHint`). |
| Change PIN after verifying current PIN | Done (`changePin`). |
| Parent gate before the dashboard | Done in the data layer: `parentSessionProvider` / `parentUnlockedProvider` (auto re-lock after 5 min in background and when Kids Mode starts) and `appEntryProvider` for first-launch routing (onboarding → PIN setup → home). The router and redesigned screens are owned by the UI track. |
| Masked keypad, PIN gate dialog, setup and change screens | Exist; being restyled to Theme B by the UI track. |

Extra: onboarding-complete flag, `refreshLockout()` for live countdowns, `attemptsBeforeLockout`, AsyncLoading keeps the previous value so the router does not flash.

## Tests

- `test/features/auth/pbkdf2_test.dart` (16): RFC vectors, hasher format and salts, 4/5/6-digit validation, hash-only storage, legacy upgrade, rehash of weak hashes, cooldown progression and cap, clock-forward / clock-back / reboot cases, onboarding flag.
- `test/features/auth/parent_security_test.dart`, `auth_notifier_test.dart`: original tests, still passing.

## Requirements satisfied

AUTH-01, AUTH-02, AUTH-04, AUTH-05 fully in the data layer; AUTH-03 data layer done, final wiring in the router (UI track).
