# Requirements: Kids Cartoon Hub

## Milestone 1 Requirements

### 1. Parent Authentication & Security (AUTH)

- **AUTH-01: First-Time Parent PIN Setup**
  - The application prompts for a 4- to 6-digit numeric PIN upon first launch with a confirmation step.
  - PIN setup must be mandatory before any parent settings or Kids Mode can be configured.
- **AUTH-02: Secure Local Storage of PIN**
  - Parent PIN must be securely hashed (e.g., PBKDF2/Argon2 or salted SHA-256) and stored using Android Keystore / Flutter Secure Storage.
  - Plaintext PIN storage is strictly prohibited.
- **AUTH-03: Protected Parent Gate**
  - Entering the Parent Dashboard from the welcome screen or exiting Kids Mode requires PIN verification.
  - The PIN entry interface must be masked to prevent shoulder-surfing by children.
- **AUTH-04: PIN Rate Limiting & Cooldown**
  - Implement progressive cooldown delays after repeated incorrect PIN attempts (e.g. 30 seconds after 5 failed attempts) to prevent brute-forcing by children.
- **AUTH-05: PIN Change & Reset**
  - Allow parents to update their PIN inside Parent Settings after verifying their current PIN.

---

### 2. Content Ingestion & URL Handling (CONT)

- **CONT-01: Direct Video URL Input**
  - Parents can input direct media URLs (e.g. `.mp4`, `.webm`, or direct HTTP streaming files).
  - URL format and protocol (HTTP/HTTPS) validation prior to download queuing.
- **CONT-02: Content Source & Metadata Detection**
  - Application queries HTTP headers (`HEAD` request) to detect content length, MIME type, and reachability.
  - Extracts suggested title from URL or metadata where available.
- **CONT-03: YouTube URL Handling & Policy Compliance**
  - The application detects YouTube video and Shorts URLs.
  - Strictly adheres to legal guidelines: informs the parent that YouTube offline extraction is unsupported without legitimate downloadable source files; no `yt-dlp` or unauthorized scraping is used.
- **CONT-04: Video Metadata Editing**
  - Parent can customize title, assign a category (Educational, Animals, Adventure, Comedy, etc.), and select or generate a thumbnail.
- **CONT-05: Parent Video Approval**
  - Only parent-approved, successfully downloaded local videos can appear in the Kids Dashboard.

---

### 3. Background Download Manager (DOWN)

- **DOWN-01: Persistent Background Downloads via WorkManager**
  - Video downloads must execute via Android WorkManager or DownloadManager to ensure downloads continue when the app is backgrounded.
- **DOWN-02: Download Lifecycle & State Management**
  - Support download states: `Queued`, `Downloading`, `Paused`, `Completed`, `Failed`, and `Cancelled`.
  - Report download progress (bytes received, total bytes, percentage).
- **DOWN-03: Automatic Retry & Network Resumption**
  - Network disconnection or transient errors automatically schedule retry attempts with exponential backoff.
- **DOWN-04: Native Completion Notifications**
  - Trigger a native Android notification when a video download finishes (e.g., "Cartoon downloaded successfully. Ready to watch!").
  - WorkManager foreground service notifications display active progress.
- **DOWN-05: Storage Quota & Duplicate Check**
  - Verify available disk space before initiating a download.
  - Detect duplicate downloads by URL and file hash.

---

### 4. Local Database & Storage Architecture (DATA)

- **DATA-01: SQLite Database with Drift**
  - Implement a typed Drift database schema with tables for `Videos`, `Categories`, `PlaybackHistory`, `DownloadTasks`, and `ParentSettings`.
- **DATA-02: App-Private File Storage**
  - Store video files and thumbnail images in Android app-private storage (`context.filesDir` / `getExternalFilesDir(null)`).
  - No broad shared storage permissions (`READ_EXTERNAL_STORAGE` or `MANAGE_EXTERNAL_STORAGE`) requested.
- **DATA-03: Playback Progress Persistence**
  - Track last playback position (in milliseconds), total duration, watch count, and completion timestamp per video.
- **DATA-04: Orphaned File & Database Cleanup**
  - Deleting a video from the Parent Dashboard cleans up both its SQLite record and the physical file on disk.
  - Automatically detect and flag corrupted or missing local files on startup.

---

### 5. Video Playback Engine (PLAY)

- **PLAY-01: Android Media3 / ExoPlayer Engine**
  - High-performance, low-latency local video playback powered by Android Media3 / ExoPlayer via Flutter Platform Channel.
- **PLAY-02: Child-Friendly Playback Controls**
  - Large, high-contrast touch targets for Play, Pause, Seek Forward (+10s), Seek Backward (-10s), and Exit Player.
  - Auto-hide controls during playback with simple tap-to-reveal.
- **PLAY-03: Fullscreen & Orientation Lock**
  - Support seamless immersive fullscreen landscape playback for cartoon viewing.
- **PLAY-04: Auto-Continuation & Resume**
  - Resume videos from the saved playback position.
  - Optional parent toggle for auto-playing the next video in the current category upon completion.
- **PLAY-05: Isolation from External Intents**
  - Playback is strictly internal to the app; disable "Open with", share intents, or external player redirection.

---

### 6. Hardware-Enforced Volume Capping (VOLM)

- **VOLM-01: Parent Maximum Volume Setting**
  - Parent sets a maximum allowed volume slider (0% to 100% of device media volume) in the session configuration.
- **VOLM-02: Native Android AudioManager Enforcement**
  - Implement native Kotlin platform channel integration with `AudioManager`.
  - Intercept and clamp volume changes so the device media stream never exceeds the parent-defined ceiling while in Kids Mode.
- **VOLM-03: In-App Child Volume Control Capping**
  - Child-facing volume slider in the player maps 0–100% of its visual scale to 0–[ParentMaxVolume]%.

---

### 7. Kids Streaming Dashboard (KIDS)

- **KIDS-01: Playful Child-Centric Visual Identity**
  - Bright, friendly color palette with rounded cards, large typography, smooth animations, and playful iconography.
- **KIDS-02: Featured Cartoons Carousel**
  - Highlight newly downloaded or parent-favorited cartoons at the top of the Kids Dashboard.
- **KIDS-03: Category Browsing**
  - Browse videos filtered by category (Educational, Animals, Adventure, Comedy, Favorites).
- **KIDS-04: Continue Watching Row**
  - Prominently display partially watched cartoons with progress bar indicators for one-tap resumption.
- **KIDS-05: Complete Sandbox Isolation**
  - Zero presence of settings icons, download queues, URL inputs, or external links.
  - All displayed content is strictly local and parent-approved.

---

### 8. Parental Session Timer & Realtime Lifecycle (SESS)

- **SESS-01: Session Duration Selector**
  - Parent selects session time (hours and minutes, e.g. 15m, 30m, 45m, 1h, 1h30m, 2h) before starting Kids Mode.
- **SESS-02: Tamper-Resistant Elapsed Realtime Tracking**
  - Track time using Android `SystemClock.elapsedRealtime()` backed by persistent timestamps in SQLite / Secure Preferences.
  - Timer does not reset if the child kills the app, restarts the device, or changes system wall-clock time.
- **SESS-03: Graceful Expiration & Session-Ended Screen**
  - When the timer reaches zero, video playback immediately halts.
  - Display a colorful, friendly "Screen Time Over!" screen with locked controls requiring parent PIN to dismiss or extend.
- **SESS-04: Emergency & Manual Parent Exit**
  - A discrete parent exit button triggers the PIN authentication prompt at any time to end the session immediately.

---

### 9. Device-Level Restrictions & Compatibility (REST)

- **REST-01: Level 1 Standard Shared-Phone Restrictions**
  - Enabled by default on all Android devices (including Infinix XOS and Tecno HiOS).
  - Android Immersive Sticky mode (`WindowInsetsControllerCompat`) hides system status bar and navigation bar.
  - Intercept Android Back button/gesture to prevent exiting Kids Mode without PIN.
- **REST-02: Level 2 Device Owner / Lock Task Mode Detection**
  - Query device capability for `DevicePolicyManager.isLockTaskPermitted()` and Device Owner status.
  - If provisioned, activate `startLockTask()` to pin the app and disable Home, Recents, and notification shade.
  - If not provisioned, gracefully fall back to Level 1 without blocking application usage.
- **REST-03: Infinix (XOS) & Tecno (HiOS) Compatibility**
  - Graceful handling of aggressive battery killer daemons, background task killing, and custom gesture navigation bars.
- **REST-04: Telephony & Emergency Call Preservation**
  - Never intercept, block, or suppress incoming phone calls or outgoing emergency calls.
  - Automatically pause video playback and release audio focus when an incoming phone call is received.

---

### 10. Local Recommendation Engine (RECO)

- **RECO-01: Recommendation Abstraction Architecture**
  - Define an extensible `RecommendationEngine` interface separating UI presentation from ranking logic.
- **RECO-02: Local Rule-Based Ranking**
  - Milestone 1 implementation ranks content based on:
    1. Recently downloaded cartoons.
    2. Most watched / frequently completed cartoons.
    3. Favorites tagged by parents.
    4. Category match based on past viewing frequency.
- **RECO-03: Extensible Metadata Schema**
  - Database schema includes fields for tags, age-rating, completion rate, and viewing frequency to support future ML recommendation models.

---

## Traceability Matrix

| Requirement ID | Phase | Delivery Milestone | Status |
|---|---|---|---|
| AUTH-01 | Phase 1 | Foundation & Parent Security | Pending |
| AUTH-02 | Phase 1 | Foundation & Parent Security | Pending |
| AUTH-03 | Phase 1 | Foundation & Parent Security | Pending |
| AUTH-04 | Phase 1 | Foundation & Parent Security | Pending |
| AUTH-05 | Phase 1 | Foundation & Parent Security | Pending |
| DATA-01 | Phase 1 | Foundation & Parent Security | Pending |
| DATA-02 | Phase 1 | Foundation & Parent Security | Pending |
| DATA-03 | Phase 1 | Foundation & Parent Security | Pending |
| DATA-04 | Phase 1 | Foundation & Parent Security | Pending |
| RECO-01 | Phase 1 | Foundation & Parent Security | Pending |
| RECO-03 | Phase 1 | Foundation & Parent Security | Pending |
| CONT-01 | Phase 2 | Download Engine & Content Management | Pending |
| CONT-02 | Phase 2 | Download Engine & Content Management | Pending |
| CONT-03 | Phase 2 | Download Engine & Content Management | Pending |
| CONT-04 | Phase 2 | Download Engine & Content Management | Pending |
| CONT-05 | Phase 2 | Download Engine & Content Management | Pending |
| DOWN-01 | Phase 2 | Download Engine & Content Management | Pending |
| DOWN-02 | Phase 2 | Download Engine & Content Management | Pending |
| DOWN-03 | Phase 2 | Download Engine & Content Management | Pending |
| DOWN-04 | Phase 2 | Download Engine & Content Management | Pending |
| DOWN-05 | Phase 2 | Download Engine & Content Management | Pending |
| PLAY-01 | Phase 3 | Native Video Player & Volume Control | Pending |
| PLAY-02 | Phase 3 | Native Video Player & Volume Control | Pending |
| PLAY-03 | Phase 3 | Native Video Player & Volume Control | Pending |
| PLAY-04 | Phase 3 | Native Video Player & Volume Control | Pending |
| PLAY-05 | Phase 3 | Native Video Player & Volume Control | Pending |
| VOLM-01 | Phase 3 | Native Video Player & Volume Control | Pending |
| VOLM-02 | Phase 3 | Native Video Player & Volume Control | Pending |
| VOLM-03 | Phase 3 | Native Video Player & Volume Control | Pending |
| KIDS-01 | Phase 4 | Kids Streaming UI & Local Discovery | Pending |
| KIDS-02 | Phase 4 | Kids Streaming UI & Local Discovery | Pending |
| KIDS-03 | Phase 4 | Kids Streaming UI & Local Discovery | Pending |
| KIDS-04 | Phase 4 | Kids Streaming UI & Local Discovery | Pending |
| KIDS-05 | Phase 4 | Kids Streaming UI & Local Discovery | Pending |
| RECO-02 | Phase 4 | Kids Streaming UI & Local Discovery | Pending |
| SESS-01 | Phase 5 | Session Timer & Device Kiosk Modes | Pending |
| SESS-02 | Phase 5 | Session Timer & Device Kiosk Modes | Pending |
| SESS-03 | Phase 5 | Session Timer & Device Kiosk Modes | Pending |
| SESS-04 | Phase 5 | Session Timer & Device Kiosk Modes | Pending |
| REST-01 | Phase 5 | Session Timer & Device Kiosk Modes | Pending |
| REST-02 | Phase 5 | Session Timer & Device Kiosk Modes | Pending |
| REST-03 | Phase 5 | Session Timer & Device Kiosk Modes | Pending |
| REST-04 | Phase 5 | Session Timer & Device Kiosk Modes | Pending |

