# Release guide: Kids Cartoon Hub

Everything needed to go from this repo to a Play Store release. Steps marked **(you)** need your accounts or keys and can't be done from the repo.

## 1. Build

Requirements: Flutter 3.50.x (stable), Android SDK platform 36 + build-tools 36, JDK 17 or newer.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release        # sideload / quick device test
flutter build appbundle --release  # what Play wants (.aab)
```

Outputs:
- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`

Gradle 9.5, Android Gradle Plugin 9.3.1, Kotlin 2.4.20, compileSdk/targetSdk 36, minSdk 26.

## 2. Signing (you)

Without a key, the release build falls back to the **debug key** so it still installs for testing. Play will reject a debug-signed upload.

1. Create an upload key once and keep it safe (never commit it):
   ```bash
   keytool -genkey -v -keystore ~/kids-hub-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` (already git-ignored, as are `*.jks`):
   ```properties
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=/absolute/path/to/kids-hub-upload.jks
   ```
3. Rebuild. In Play Console, turn on **Play App Signing** and upload this as the upload key.

Decide the final application id before the first upload; it can never change afterwards. Current: `com.kidscartoon.hub.kids_cartoon_hub` (in `android/app/build.gradle.kts`).

## 3. Play Console setup (you)

1. Create the app: category **Parenting** or **Entertainment**, free with in-app purchases, **contains no ads**.
2. **Target audience and content**: choose the age groups (for example 5 and under, 6–8) and the parent audience. This puts the app under the **Families policy**.
3. **Products** (Monetize > Products). The ids must match exactly:
   - Subscription `premium_monthly`, one auto-renewing base plan, monthly.
   - Subscription `premium_yearly`, one auto-renewing base plan, yearly.
   - One-time product `premium_lifetime` (non-consumable).
4. **License testing**: add your Gmail as a license tester (Setup > License testing) so test purchases are free.
5. **Internal testing track**: upload the signed `.aab`, add yourself as a tester, install from the opt-in link, then buy each plan and press Restore. Billing only works for builds installed from Play.
6. **App content**:
   - Data safety: no data collected, no data shared, no data leaves the device (see section 5).
   - Ads: No.
   - Foreground service declaration: `dataSync`, used for "user-initiated download of video files the parent added".
   - Privacy policy URL: host the text from section 5 (for example as a GitHub Pages page) and paste its link.
7. **Store listing**: use section 4.

## 4. Store listing text

**App name:** Kids Cartoon Hub: Safe Offline Videos

**Short description (80 chars max):**
Parent-approved cartoons, offline. Timer, volume limit and PIN lock built in.

**Full description:**
Kids Cartoon Hub gives your child a calm, safe place to watch only the videos you chose.

You add videos as a parent. Kids only see what you approved.
• Add direct video links (MP4, WebM) or import videos already on your phone
• Videos download in the background and play fully offline
• Sort videos into categories and mark favourites

Screen time that ends calmly
• Pick a session length before you hand over the phone
• A gentle ring shows time passing, with no stressful countdown
• When time is up, playback stops and only your PIN unlocks the phone

A volume limit you set
• Choose a maximum volume. The phone's volume buttons can't go past it during Kids Mode

A kids area made for little hands
• Big pictures, big buttons, no reading needed
• No settings, links, browsing or prices anywhere in the kids area

Private by design
• No ads. No tracking. No accounts. Nothing leaves your phone
• Your PIN is stored only as a secure, salted hash

Premium (optional, inside the PIN-protected parent area)
• Unlimited videos (free keeps up to 10)
• Separate profiles for each child
• Schedules and bedtime
• Your own categories
• Watch reports by day and category

Note: Kids Cartoon Hub does not download videos from YouTube or other streaming sites. Use direct video links you have the right to download, or videos already on your phone.

**Screenshots:** `docs/screenshots/` holds phone renders of every screen (a1_dashboard, c1_kids_home, c3_player, b5_paywall and others). For the listing, take real-device screenshots of the same screens with your own videos.

## 5. Privacy policy text

> **Privacy policy: Kids Cartoon Hub**
>
> Last updated: [date]
>
> Kids Cartoon Hub works entirely on your device. We do not collect, store, sell or share any personal information from parents or children.
>
> - **No accounts, ads, analytics or tracking.** The app contains no advertising or analytics software.
> - **Videos and settings stay on your phone.** Videos you add, their titles and categories, watch history, session settings and profiles are stored only in the app's private storage on your device. Uninstalling the app deletes them.
> - **Your PIN** is stored only as a salted, one-way hash in the device's secure storage. It never leaves the device.
> - **Internet use.** The app connects to the internet only to download video links that a parent enters, and to Google Play to process optional Premium purchases. We do not receive any of this information.
> - **Purchases** are handled by Google Play under Google's privacy policy. We do not see payment details.
> - **Children.** The kids area has no links, ads, purchases or ways to contact anyone. All purchases are behind the parent PIN.
> - **Contact:** [your email]

## 6. Families policy checklist

| Requirement | How the app meets it |
|---|---|
| No ads, or only certified ad SDKs | No ads and no ad SDKs |
| No analytics or identifiers from children | No analytics, no advertising ID, no accounts |
| Purchases behind a parent gate | Paywall reachable only inside the PIN-protected parent area |
| No external links or browsing for kids | Kids area has no links, URL fields, settings or share |
| No deceptive purchase design | Store prices, billing period and renewal shown; nothing pre-selected; no countdown; "Not now" and Restore always visible |
| Content suitable for children | Only videos the parent added and approved appear |
| No YouTube or streaming-site downloading | YouTube links are detected and explained; no extractors |
| Permissions minimal | INTERNET, POST_NOTIFICATIONS, foreground service (downloads). No storage, phone, location, camera or microphone |
| Data safety form accurate | No data collected or shared |
| Privacy policy | Text in section 5 |

## 7. Test on a real phone before release

The code and unit/widget tests pass in CI-like conditions, but these need a device (ideally an Infinix or Tecno phone as well as a stock Android phone):

1. First launch: onboarding, PIN setup, dashboard.
2. Add a direct MP4 link; watch the progress notification; lock the screen and come back; the "Ready to watch" notification appears.
3. Paste a YouTube link: the explanation appears and nothing is saved.
4. Edit title and category, favourite it, regenerate the thumbnail.
5. Session setup: 15 min, volume 40%. Start Kids Mode. The status and navigation bars hide; back does nothing; the hardware volume keys stop at 40%.
6. Play a video, leave it, come back: it resumes. Receive a phone call: playback pauses and the call works normally.
7. Kill the app mid-session and reopen: the timer continues. Let it expire: "Screen time is over" appears and only the PIN unlocks.
8. Long-press the faint lock corner, enter the PIN, end Kids Mode: everything is released.
9. From an internal-test install: buy each plan, restore, and check the free-tier limit (11th video) is lifted.
10. On Infinix/Tecno: allow the app in the phone's battery settings (the session screen links there) and confirm downloads finish in the background.
