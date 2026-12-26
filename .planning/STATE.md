# Project State: Kids Cartoon Hub

## Project Reference

- **Project**: Kids Cartoon Hub
- **Description**: Parent-controlled, offline-first Android cartoon application for personal shared phones (Infinix, Tecno, and standard Android).
- **Core Value**: Safe, parent-approved local cartoon streaming for young children with hardware volume limits, tamper-resistant session timers, and device restrictions.
- **Active Milestone**: `v1.0 MVP`
- **Current Phase**: Phase 1 — Foundation, Local Database & Parent Security

---

## Current Position

- **Phase**: All 5 phases implemented, plus UI restyle and monetization (2026-12-27)
- **Status**: Code complete, 197 tests passing; awaiting device test pass and Play Console setup
- **Progress**: `[██████████] 100%` of code (5/5 phases); release steps in docs/RELEASE.md

| Phase | Status | Blockers |
|---|---|---|
| Phase 1: Foundation, Local Database & Parent Security | Done (01-03-SUMMARY.md written) | - |
| Phase 2: Background Download Engine & Content Management | Done | Device check |
| Phase 3: Native Video Player & Audio Volume Capping | Done | Device check |
| Phase 4: Kids Streaming Dashboard & Local Discovery | Done | - |
| Phase 5: Parental Session Timer & Device Kiosk Modes | Done | Device check |

---

## Architectural Decisions & Accumulated Context

- **Platform & Tech Stack**: Flutter with Dart for dual UI themes; Kotlin platform channels for native Android features.
- **Playback Engine**: Android Media3 / ExoPlayer for offline MP4/WebM video rendering with custom child-friendly controls.
- **Download Architecture**: Android WorkManager for guaranteed background download tasks, retry policies, and status notifications.
- **Local Persistence**: Drift (SQLite) in app-private storage; no shared storage permissions (`READ_EXTERNAL_STORAGE`) requested.
- **Security & PIN**: Android Keystore / Flutter Secure Storage for salted & hashed PIN storage and rate-limiting. Plaintext storage is forbidden.
- **Audio Enforcement**: Native `AudioManager` enforcement rather than UI-only restrictions to strictly respect the parent volume ceiling.
- **Content Policy**: Strict legal compliance. Direct MP4/WebM URLs supported. YouTube URLs explicitly flagged as unsupported for offline ripping.
- **Two-Tier Restrictions**:
  - *Level 1 (Default)*: Immersive sticky mode, back-gesture interception, window focus monitor.
  - *Level 2 (Optional)*: `DevicePolicyManager` Lock Task mode capability detection.
- **Telephony & Safety**: Emergency calls and incoming phone calls are strictly preserved and never suppressed.

---

## Session Continuity

- **Last Action**: Phase 1 plans created (01-01, 01-02, 01-03) covering scaffolding, Drift database, app-private storage, and parent PIN security.
- **Immediate Next Step**: Run `/gsd-execute-phase 1` to begin executing Phase 1 plans.

