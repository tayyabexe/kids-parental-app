# Project: Kids Cartoon Hub

## 1. Executive Overview

**Kids Cartoon Hub** is a parent-controlled, offline-first Android mobile application built for parents who want to provide young children with a safe, fun, and strictly controlled video-watching environment. 

The application solves a critical problem for parents sharing their personal Android smartphones (notably popular devices like Infinix running XOS and Tecno running HiOS): preventing children from accessing inappropriate content, wandering into unintended apps or settings, exceeding healthy viewing times, or listening at damaging volume levels.

The application operates completely offline without requiring any external backend, cloud infrastructure, user tracking, or third-party advertising.

---

## 2. Core Value Proposition & Two Separate Dashboards

The application is structured into two completely distinct user experiences:

1. **Parent Dashboard (Secure Management)**
   - Protected by a secure local PIN (stored in Android Keystore / Flutter Secure Storage).
   - Allows parents to add cartoon videos via direct URLs (MP4, WebM), monitor download progress, manage video metadata and categories, configure session timers, and set a hard maximum playback volume limit.
   - Handles YouTube links cleanly: recognizes them, informs the parent that unauthorized offline scraping is not supported, and prevents unplayable entries.
   - Activates restricted Kids Mode with custom session parameters.

2. **Kids Dashboard (Child-Friendly Entertainment)**
   - Bright, vibrant, touch-friendly UI resembling a commercial streaming service (large visual cards, rounded shapes, playful icons).
   - Zero access to system settings, downloads, internet browsing, file management, or external links.
   - Categorized browsing (Educational, Adventure, Animals, Comedy, Favorites, Continue Watching).
   - Video playback powered by Android Media3 / ExoPlayer with child-safe controls and strict hardware-level volume capping.
   - Uncompromising timer enforcement: automatically halts playback when time is up and displays a child-friendly session-ended overlay requiring parent PIN to unlock.

---

## 3. Technology Stack & Architecture

- **Mobile Platform**: Android exclusively (API Level 26+ / Android 8.0+ up to Android 14+).
- **UI Framework**: Flutter with Dart (Material Design 3 custom design system with two distinct themes for Parent and Kids modes).
- **Native Android Layer**: Kotlin via Flutter Platform Channels (`MethodChannel` and `EventChannel`).
- **Video Playback Engine**: Android Media3 / ExoPlayer with custom Flutter UI controller.
- **Background Downloads**: Android WorkManager with persistent retry, network constraints, foreground service notifications, and duplicate URL detection.
- **Local Persistence**: Drift (SQLite for Dart) with schema migrations, relational indexing, and clean repository abstractions.
- **Local File Storage**: Android App-Private Storage (`context.filesDir` / `getExternalFilesDir(null)`) for downloaded media and thumbnails. No shared storage permissions needed.
- **Security & Keystore**: Android Keystore backed storage (via `flutter_secure_storage`) for hashed PIN verification and rate-limiting attempt states.
- **Audio Enforcement**: Native Android `AudioManager` enforcement intercepting volume limits rather than UI-only constraints.
- **Device Kiosk Restrictions**:
  - *Level 1 (Standard Shared-Phone Mode)*: Immersive sticky mode, back-gesture interception, window focus monitoring, and parent PIN exit.
  - *Level 2 (Dedicated Device / Device Owner Mode)*: Optional advanced mode supporting `DevicePolicyManager` Lock Task Mode without forcing users to wipe their personal phones.

---

## 4. Key Constraints & Guiding Principles

1. **100% Offline-First**: Zero reliance on cloud servers, Firebase, Supabase, or external APIs for core playback and management.
2. **Child Privacy & Safety**: Absolute zero analytics SDKs, zero advertising, zero telemetry, and zero data extraction.
3. **Legal Content Ingestion**: Supports direct downloadable media. Explicitly refuses illegal or unsupported YouTube extraction (no `yt-dlp` workarounds), providing transparent error messaging to parents.
4. **Device Compatibility (XOS / HiOS Focus)**: Account for aggressive battery management, gesture navigation quirks, and background execution policies on Infinix and Tecno devices.
5. **Telephony & Emergency Preservation**: Never block incoming phone calls or suppress emergency calls during Kids Mode.
6. **Robust Session Timer**: Timer persists elapsed realtime (`SystemClock.elapsedRealtime()`) across app crashes, activity recreation, and accidental phone restarts.

---

## 5. Milestone 1 Goals

Deliver an end-to-end working Android APK demonstrating:
- First-time parent PIN setup and secure authentication.
- Direct URL video downloading with persistent WorkManager tasks and progress notifications.
- Local SQLite metadata storage with Drift and app-private video saving.
- Full offline video playback using Media3 / ExoPlayer with parent-capped volume.
- Playful Kids Dashboard with category filtering and playback resumption.
- Parental session timer with tamper-resistant elapsed time tracking and seamless parent PIN exit.
- Level 1 shared-phone restrictions with clear runtime capability detection.

