# Roadmap: Kids Cartoon Hub

## Milestones

- 🚧 **v1.0 MVP — Parent-Controlled Offline Cartoon App for Android** (In Progress)

## Phases

- [ ] **Phase 1: Foundation, Local Database & Parent Security** - Flutter scaffolding, Drift SQLite schema, app-private file storage, and Keystore-backed PIN authentication system.
- [ ] **Phase 2: Background Download Engine & Content Management** - WorkManager background downloading, progress notifications, URL validation, and metadata management.
- [ ] **Phase 3: Native Video Player & Audio Volume Capping** - Media3 / ExoPlayer integration via platform channels, child-safe player controls, and AudioManager volume capping.
- [ ] **Phase 4: Kids Streaming Dashboard & Local Discovery** - Colorful child-friendly browsing UI, category carousels, continue watching row, and local recommendation rules.
- [ ] **Phase 5: Parental Session Timer & Device Kiosk Modes** - Elapsed realtime session tracking, Level 1 shared-phone lock, optional Device Owner mode, and safe PIN exit.

---

## Phase Details

### Phase 1: Foundation, Local Database & Parent Security
**Goal**: Establish the core Flutter + Kotlin Android project architecture, typed SQLite database via Drift, app-private storage, and secure parent PIN authentication.
**Depends on**: Nothing (first phase)
**Requirements**: AUTH-01, AUTH-02, AUTH-03, AUTH-04, AUTH-05, DATA-01, DATA-02, DATA-03, DATA-04, RECO-01, RECO-03
**Success Criteria** (what must be TRUE):
  1. User is guided through a mandatory 4–6 digit PIN setup with confirmation on initial application launch.
  2. Parent PIN is securely hashed and stored in Android Keystore / Flutter Secure Storage (never stored as plaintext).
  3. Parent authentication gate protects configuration screens with rate-limiting lockouts after repeated incorrect attempts.
  4. Typed SQLite database (Drift) is operational, holding initial tables for Videos, Categories, History, and Settings in app-private storage.
  5. Recommendation abstraction interfaces and data models are defined ready for rule-based ranking.
**Plans**: 01-01, 01-02, 01-03
**UI hint**: yes

### Phase 2: Background Download Engine & Content Management
**Goal**: Enable parents to add videos via direct URLs, manage background downloads via Android WorkManager with progress notifications, and categorize approved media.
**Depends on**: Phase 1
**Requirements**: CONT-01, CONT-02, CONT-03, CONT-04, CONT-05, DOWN-01, DOWN-02, DOWN-03, DOWN-04, DOWN-05
**Success Criteria** (what must be TRUE):
  1. Parent can paste a direct media URL (MP4/WebM) and see format validation, reachable status, and storage requirements before downloading.
  2. Pasting a YouTube link clearly explains to the parent that unsupported offline scraping is prevented, keeping the app compliant and free of broken entries.
  3. WorkManager background task downloads the video file reliably even when the app is minimized, updating progress notifications.
  4. Download completion triggers a native notification ("Cartoon downloaded successfully. Ready to watch!") and registers the file in SQLite.
  5. Parent can edit title, select category (Educational, Animals, Adventure, Comedy), toggle favorites, and delete files cleanly from disk.
**Plans**: TBD
**UI hint**: yes

### Phase 3: Native Video Player & Audio Volume Capping
**Goal**: Integrate Android Media3 / ExoPlayer for high-performance offline video playback with child-adapted controls and hardware-level maximum volume enforcement.
**Depends on**: Phase 1, Phase 2
**Requirements**: PLAY-01, PLAY-02, PLAY-03, PLAY-04, PLAY-05, VOLM-01, VOLM-02, VOLM-03
**Success Criteria** (what must be TRUE):
  1. Downloaded cartoon files play smoothly offline in fullscreen landscape without any network connection.
  2. Player interface provides large, child-adapted controls for Play/Pause, 10-second seek skips, and progress tracking.
  3. Playback position is continuously saved to SQLite, allowing the video to be resumed seamlessly later.
  4. Native Kotlin AudioManager integration clamps the device media volume so it physically cannot exceed the parent-configured percentage ceiling.
  5. Player cannot trigger external Android intents or open third-party media players.
**Plans**: TBD
**UI hint**: yes

### Phase 4: Kids Streaming Dashboard & Local Discovery
**Goal**: Build the vibrant, child-safe Kids Dashboard mimicking a commercial streaming service with category filters, "Continue Watching", and local recommendation ranking.
**Depends on**: Phase 1, Phase 3
**Requirements**: KIDS-01, KIDS-02, KIDS-03, KIDS-04, KIDS-05, RECO-02
**Success Criteria** (what must be TRUE):
  1. Child experiences a colorful, playful interface with large cartoon cards, rounded corners, and fluid transitions.
  2. Cartoons are discoverable via "Featured Cartoons", "Continue Watching" (with visual progress bars), and category filters (Educational, Animals, etc.).
  3. Local recommendation engine automatically surfaces recently downloaded and frequently watched cartoons at the top.
  4. Kids Dashboard is strictly isolated: no settings icons, download queues, URL inputs, web links, or external access are visible or clickable.
**Plans**: TBD
**UI hint**: yes

### Phase 5: Parental Session Timer & Device Kiosk Modes
**Goal**: Implement tamper-resistant session timer countdown and two-level device restriction modes (Level 1 shared phone and Level 2 Device Owner Lock Task) with secure PIN exit.
**Depends on**: Phase 1, Phase 4
**Requirements**: SESS-01, SESS-02, SESS-03, SESS-04, REST-01, REST-02, REST-03, REST-04
**Success Criteria** (what must be TRUE):
  1. Parent can configure session duration (e.g., 30m, 1h, 1h30m) and maximum volume before launching Kids Mode.
  2. Timer tracks elapsed realtime (`SystemClock.elapsedRealtime()`) and cannot be reset by restarting the app or modifying system clock.
  3. Level 1 shared-phone restrictions engage sticky immersive mode, intercept the Android Back button/gesture, and retain focus inside the app.
  4. System capability detection checks for optional Level 2 Device Owner / Lock Task mode without forcing factory reset on personal phones.
  5. Incoming phone calls and emergency calls are preserved and never blocked, pausing video playback automatically.
  6. When the timer expires, playback stops immediately and displays a child-friendly "Screen Time Over!" screen unlockable only with the parent PIN.
  7. Parent can trigger the secure exit dialog at any time, enter their PIN, and instantly release all restrictions to return to normal phone usage.
**Plans**: TBD
**UI hint**: yes

---

## Progress

| Phase | Plans Complete | Status | Completed |
|---|---|---|---|
| 1. Foundation, Local Database & Parent Security | 0/3 | Ready to execute | - |
| 2. Background Download Engine & Content Management | 0/0 | Not started | - |
| 3. Native Video Player & Audio Volume Capping | 0/0 | Not started | - |
| 4. Kids Streaming Dashboard & Local Discovery | 0/0 | Not started | - |
| 5. Parental Session Timer & Device Kiosk Modes | 0/0 | Not started | - |

