# Phase 1 Context: Foundation, Local Database & Parent Security

## Executive Summary

Phase 1 establishes the foundational architecture for **Kids Cartoon Hub**. It scaffolds the Flutter Android application with Kotlin native support, creates the typed SQLite database layer via Drift, configures app-private media storage, and implements the secure Parent PIN authentication and hint recovery system backed by Android Keystore.

---

## Decisions

### D-01: State Management Architecture
- **Framework**: Standardize on **Flutter Riverpod** (`flutter_riverpod`).
- **Pattern**: Notifier and AsyncNotifier providers for testable, reactive state management across all app domains (auth, database, downloads, player, and sessions).
- **Structure**: Feature-driven module architecture (`features/auth`, `features/content`, `features/player`, `features/kids`, `core/database`, `core/storage`, `core/theme`).

### D-02: Parent PIN Format & Rate Limiting
- **Format**: Fixed **4-digit numeric PIN** (0000–9999).
- **Storage**: Never stored as plaintext. Salted and hashed using SHA-256 with a unique random salt per device, stored securely in `flutter_secure_storage` backed by the Android Keystore.
- **Lockout Policy**: Progressive lockout mechanism:
  - 5 consecutive failed attempts triggers an immediate 30-second lockout.
  - Subsequent failed attempts double the lockout duration (60s, 120s, up to 5 minutes max).
  - Lockout state and timestamp are stored securely so killing the app does not clear the active lockout.

### D-03: PIN Recovery & Security Hint
- **Initial Setup**: When setting up the PIN for the first time, the parent must also provide a **PIN Hint** or answer to a security prompt (e.g., "Parent's favorite childhood cartoon" or custom hint).
- **Hint Reveal**: After 3 failed attempts, a "Show Hint" option becomes available on the PIN screen.
- **Child Protection**: The hint is designed for parent memory recall and does not reveal the numeric PIN directly.

### D-04: Storage Architecture & Directory Structure
- **Storage Target**: **App-private external storage** (`context.getExternalFilesDir(null)`) accessed via `path_provider`.
- **Rationale**: Keeps heavy video files from exhausting the primary internal system flash on budget Infinix (XOS) and Tecno (HiOS) devices.
- **Security & Permissions**: Because storage is app-private (e.g. `/Android/data/com.kidscartoon.hub/files/`), it requires zero runtime storage permissions (`READ_EXTERNAL_STORAGE` or `MANAGE_EXTERNAL_STORAGE`) on modern Android, while remaining isolated from standard gallery or file manager scans.
- **Directory Layout**:
  - `.../files/videos/` — downloaded MP4/WebM video files.
  - `.../files/thumbnails/` — video cover images.
  - `.../files/cache/` — temporary download segments before integrity validation.

### D-05: Local Persistence with Drift (SQLite)
- **Engine**: SQLite using **Drift** (`drift`, `drift_flutter`, `sqlite3_flutter_libs`).
- **Core Entities**:
  - `Videos`: `id`, `title`, `sourceUrl`, `sourceType`, `localFilePath`, `thumbnailPath`, `durationMs`, `fileSizeBytes`, `categoryId`, `downloadStatus`, `isParentApproved`, `isFavorite`, `watchCount`, `lastWatchedAt`, `createdAt`.
  - `Categories`: `id`, `name`, `iconName`, `sortOrder`, `isDefault`. Default seeded categories: *Educational*, *Animals*, *Adventure*, *Comedy*, *Favorites*.
  - `PlaybackHistory`: `id`, `videoId`, `positionMs`, `durationMs`, `completed`, `updatedAt`.
  - `ParentSettings`: `id`, `sessionDurationMinutes`, `maxVolumePercent`, `pinHint`, `level2KioskEnabled`, `updatedAt`.
  - `RecommendationMetrics`: `videoId`, `tagsJson`, `targetAgeGroup`, `completionPercentage`, `viewFrequency` (satisfies `RECO-01` and `RECO-03` for future ML extensibility).
- **Resilience**: Database migrations enabled; startup integrity check flags any records whose physical files on disk have been deleted or corrupted.

### D-06: Dual-Theming Visual System
- **Parent Theme**: Clean, professional Material 3 interface (Slate / Deep Indigo / Cool Grey palette) with high information density, standard touch targets, and clear status indicators.
- **Kids Theme**: Vibrant, high-contrast, playful interface (Sunburst Yellow, Aqua Teal, Bubblegum Coral) with rounded cards (16–24dp radius), oversized icons, and touch targets of at least 56dp for small children.

---

## the agent's Discretion

- **File Naming & Code Generation**: Use `build_runner` for Drift and Riverpod code generation.
- **Platform Channel Setup**: Prepare the native Kotlin platform channel structure in `MainActivity.kt` with a standardized channel namespace (`com.kidscartoon.hub/native`) to support audio volume, kiosk modes, and WorkManager in subsequent phases.
- **Seed Data**: Pre-populate the 5 standard cartoon categories upon database initialization.

---

## Deferred Ideas (Out of Scope for v1)

- **Biometric Unlock (Fingerprint / Face ID)**: Deferred to v2. Budget Infinix/Tecno phones frequently have unreliable or manufacturer-fragmented biometric APIs; a clean 4-digit PIN ensures 100% universal reliability.
- **Cloud Backup & Sync**: Strictly out of scope per non-negotiable offline-only specification.
- **Custom ML Recommendation Model**: The interface abstraction and database schema are created in Phase 1, but machine learning models are deferred to future milestones.

