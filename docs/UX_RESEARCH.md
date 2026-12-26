# UX research: Kids Cartoon Hub (December 2026)

Scope: what 2026 kids video apps and parental-control dashboards do well, what Google Play's Families policy requires of the UI, and the concrete rules this app follows in each of its three visual themes (`design/modern-ui-2026`).

Everything below was read on 2026-12-26. Quotes are short paraphrases unless marked.

## 1. Sources

| # | Source | URL | Used for |
|---|---|---|---|
| S1 | Google Play Families Policies (Play Console Help) | https://support.google.com/googleplay/android-developer/answer/9893335 | Policy rules: data, SDKs, monetization format, "adult action" |
| S2 | Google for Developers, Building for kids: Designing engaging apps | https://developers.google.com/building-for-kids/designing-engaging-apps | Non-reader navigation, gestures, touch targets, parent gate |
| S3 | Google Play, Teacher Approved program | https://google.play/business/programs/teacherapproved/ | Rating criteria: UI ease, visuals, IAP effect on child experience |
| S4 | YouTube Kids Help, Limit screen time | https://support.google.com/youtubekids/answer/6130558 | Timer flow, "Time's up" lock, passcode to continue |
| S5 | University of Washington, "Two-minute warnings make kids' screen time tantrums worse" (Hiniker, Kientz et al.) | https://www.washington.edu/news/2016/05/05/two-minute-warnings-make-kids-screen-time-tantrums-worse/ | How a session should end |
| S6 | Google Family Link, product page and Help "Manage your child's screen time" | https://families.google/familylink/ , https://support.google.com/families/answer/7103340 | Parent dashboard patterns: daily limit, bedtime, per-app time |
| S7 | FTC, "Bringing Dark Patterns to Light" (2022) and subscription enforcement statement (2021) | https://www.ftc.gov/system/files/ftc_gov/pdf/P214800+Dark+Patterns+Report+9.14.2022+-+FINAL.pdf , https://www.ftc.gov/news-events/news/press-releases/2021/10/ftc-ramp-enforcement-against-illegal-dark-patterns-trick-or-trap-consumers-subscriptions | Honest paywall copy, easy cancel, no tricks around kids' purchases |
| S8 | UXPA Magazine, "Playful Interfaces: Designing Interactive Experiences for Children" | https://uxpamagazine.org/playful-interfaces/ | Larger targets for younger kids, literal symbols |
| S9 | HealthyChildren.org (AAP), Screen Time & Temper Tantrums | https://www.healthychildren.org/English/family-life/Media/Pages/screen-time-and-temper-tantrums-helpful-tips-for-parents.aspx | Calm, non-lecturing end of screen time |
| S10 | Qustodio product site | https://www.qustodio.com/en/ | Parent reports: time per app per day, at a glance |

## 2. Findings

### 2.1 Kids video apps (YouTube Kids, PBS Kids Video, Netflix Kids, Kidoodle patterns)
- **Non-readers navigate by picture.** Icons for navigation, always visible; familiar symbols (home, back, play, pause); no text-only buttons (S2). Symbols should be literal, not abstract, for under-4s (S8).
- **Big, forgiving targets and simple gestures.** Tap and swipe; avoid double-tap, pinch, multi-finger (S2). The younger the child, the larger the target (S8).
- **Most important content first.** Lead with what matters and hint that more scrolls (S2). Streaming kids apps all use one large hero poster plus horizontal rows ("Continue watching", categories).
- **Feedback after every action** with visuals (and sound where available), because many under-5s can't read (S2). Errors should be encouraging, not textual (S2).
- **Sessions end behind a lock.** YouTube Kids shows a "Time's up!" screen and locks the app until the parent passcode is entered (S4).
- **How the end feels matters.** UW's diary study found two-minute warnings made 1 to 5 year olds *more* upset; endings at a natural stopping point, routines, and endings "blamed on the technology" went more smoothly. Parents named autoplay as a driver of battles (S5). AAP advises a calm end without lecturing (S9).

### 2.2 Parental-control dashboards (Family Link, Screen Time, Qustodio)
- The first screen answers "how much today?" with one big number against a limit (Family Link: "2 hr limit", per-app time) (S6).
- Controls are grouped by intent: daily limit, bedtime/downtime, per-app limits, all one tap from the dashboard (S6).
- Reports are glanceable: time per day, per app, with a simple chart; detail on tap (S10).
- Adult-only areas are gated by "adult action" (PIN, password) rather than trivia children can answer (S1 social-features definition, S2 "gate parental controls").

### 2.3 Google Play Families policy rules that touch the UI (S1, S3)
- **Ads:** the app shows none. (If it did, ads would be limited to certified SDKs, no full-screen or launch interstitials, closeable within 5 s, clearly distinct from content.)
- **Monetization format:** no deceptive placement, nothing that causes inadvertent taps by children, no "shocking or emotionally manipulative tactics" to drive in-app purchases. Teacher Approved reviewers also judge how IAP affects a child's experience (S3).
- **Data:** no AAID, device IDs, location, or phone number; disclose everything collected. This app collects nothing and makes no network calls except parent-initiated downloads.
- **No webview-only app, no affiliate links;** nothing in the kids area can open a browser or external app.
- **Target audience** declared accurately in Play Console; the store listing must match.
- **Adult action** = PIN/password/etc. The parent PIN is that gate.

### 2.4 Honest purchase design (S7)
- Disclose price, billing period, renewal and how to cancel *up front and as prominently as the offer*.
- Cancellation must be as easy as signing up; no maze, no guilt copy, no fake urgency or countdowns.
- Children's purchases must not happen without parental involvement.

## 3. Rules this app applies

### 3.1 Everywhere
1. No ads, no analytics, no external links reachable from kids screens. The only network action is a parent-started download.
2. Every screen has styled loading, empty, error and success states.
3. Text contrast at least 4.5:1; works at 200% text scale; Semantics labels on every icon-only control; respects `MediaQuery.disableAnimations` (no slides or bounces when set).
4. Themes never mix on one screen.

### 3.2 Theme A: parent area (grey bento, cobalt)
1. **Dashboard answers "today" first**: watch time today as a half gauge against the session preset, then storage, videos ready, active downloads (S6, S10).
2. **One primary colour job per screen.** Cobalt card = the single most important thing on the screen (Premium status, or Start Kids Mode). Black card = the single secondary focus. Never more than one of each.
3. **Orange means act.** Only for a failed download, low storage, or a timer ending. Text on orange uses `alert-ink` on `alert-soft`, never white on orange.
4. **Real data only.** Charts appear only when there is data; otherwise a calm empty state that says how to get data.
5. **Status chips are grey with a coloured dot** so colour never carries meaning alone; the label always says the state.
6. **Kiosk honesty.** The session screen says plainly what Level 1 can and cannot block, and shows Level 2 only if the device supports it.
7. **Touch targets at least 48 dp.**

### 3.3 Theme B: onboarding, PIN, paywall (dark violet glow)
1. **Calm and short.** Onboarding is three pages: what the app does; it's offline and private; why YouTube links can't be saved (explained gently, with what to do instead).
2. **PIN = adult action** (S1). 4 to 6 digits, masked dots, confirm step, visible cooldown after repeated failures, no "forgot PIN" trivia a child could answer.
3. **Paywall is honest** (S1 monetization, S7):
   - reached only from parent screens behind the PIN; never from kids screens, never on launch;
   - shows each plan's store price and billing period, that subscriptions renew, and how to cancel (Play subscriptions);
   - one equally weighted choice per plan, no pre-ticked upsell, no countdown, no "only today", no guilt in the close button ("Not now");
   - "Restore purchases" always visible; a clear state when Play Billing is unavailable.
4. One static glow, no animated glow (design brief).

### 3.4 Theme C: kids area and player (playful gradient posters)
1. **Pictures over words.** Every control is an icon a non-reader recognises (play, pause, back 10, forward 10, home). Titles are secondary, short, and large (S2, S8).
2. **One focal poster** at the top (KIDS-02), then rows: Continue Watching with progress strips (KIDS-04), categories as big round bubbles with literal icons (KIDS-03), favourites.
3. **Targets at least 64 dp**; tap only; no long-press, pinch or double-tap for children (S2).
4. **Nothing for grown-ups is visible** (KIDS-05): no settings, URLs, downloads, prices or links. The parent exit is a small, low-contrast corner control that needs a deliberate long-press, then the PIN.
5. **Time remaining is ambient, not a countdown.** A soft ring that slowly empties; no numbers ticking, no warning pop-ups or alarms in the last minutes (S5).
6. **The end is calm and "the app's rule", not a punishment** (S5, S9): a friendly "Screen time is over" scene built from shapes, no flashing, no sad faces; controls locked; parent PIN to extend or end (SESS-03). Bedtime uses a "sleep time" moon variant.
7. **Autoplay-next is off by default** and a parent choice (S5 found autoplay drives conflict).
8. **Player:** landscape, immersive, huge auto-hiding controls, child volume slider mapped to the parent ceiling, no share or open-with.

## 4. What changed in the design because of this research
- Removed the idea of a "5 minutes left" banner for children; the remaining-time ring changes slowly instead (S5).
- Autoplay-next defaults to off and is explained to the parent in the session setup (S5).
- Paywall copy lists renewal and cancellation next to the price, and the dismiss button is a neutral "Not now" (S7).
- Status chips always carry a word as well as a dot, so meaning never depends on colour alone.
- Parent exit from Kids Mode uses long-press on a discreet corner, which is not a gesture children are taught anywhere else in the app (S2 says avoid long-press for kids, which makes it a good adult-only gesture).
