Restyle TowTrack to match my saved design reference. This is a visual change only: every feature must behave exactly as it does now.

## Read first
1. D:\DevKit\design-refs\modern-ui-2026\DESIGN.md and tokens.css. The CSS is a reference for values only; TowTrack is Flutter.
2. Open and look at every image in D:\DevKit\design-refs\modern-ui-2026\screenshots with the Read tool. `A*` = Theme A (study these most, starting with A1 and A4), `B*` = Theme B, `C*` = Theme C. B3 is only an extra dashboard example. Ignore the mouse pointer, slide arrows and dots, and the monitor frame and tilt: those are not part of the design. Before showing me the pilot, compare it with A1 and A4 and list what still differs.
3. CLAUDE.md, PROGRESS.md, .agent_handoff/design_rules.md, and sections 3 to 7 of .agent_handoff/v2/R3_design_system.md.
4. All of towtrack_workspace/packages/towtrack_ui/lib.

This brief wins over those files on colour, type weight, card style and radius. Their rules on wording, screen states, accessibility, motion and performance still apply. After I approve the pilot, update R3 and design_rules.md so they agree with this brief.

## The look
Theme A (the ZTRUCT dashboard) is the style for all three apps. Theme B is only for login, register and onboarding. Theme C only guides onboarding headlines: short text, one accent-coloured phrase, one focal object. Never mix themes on one screen.

**Colour, light mode**
- Page background #D8D8D8. Cards white, with no border and no shadow. Pills and round icon buttons #E8E8E8.
- Brand and driver accent: #1442BC. Keep customer teal and dispatcher indigo so people can still tell the apps apart.
- At most one card per screen filled with the role accent, and at most one black card. Use them for the most important live information.
- Orange #EB6B20 replaces the current `hazard` colour and means "someone must act". Text on it is dark ink, not white. Pale teal #A2CCD0 is for chart data only.
- Keep the TtTone job-status colours and meanings unchanged.

**Colour, dark mode**
- Keep the existing dark backgrounds. Apply the same shapes and layout, separating cards by lighter fills. The black card becomes the lightest surface.

**Type**
- Urbanist for headlines, titles and large numbers: weight 400 at 26px and above, 500 below that. Inter stays for body, labels, buttons and small text. Keep the Arabic and Urdu fonts.
- Bundle Urbanist in towtrack_ui as static files; never fetch it at runtime. Ask me before downloading it. If it has no tabular figures, keep Inter for numbers that change live.
- Driver active-job screens keep weight 600 or more and the existing large sizes, because they are read while driving.

**Shape and layout**
- Cards 28px radius, with 10px gaps between cards in a grid. Buttons, chips and icon buttons are pills or circles.
- Phone: one column, with paired half-width cards only for short metrics. Dispatcher at 840px and wider: bento grid, with the live map or main visual on the left and data cards on the right.
- Standard card: icon in a circle, title, status chip, small label, large value, optional round arrow button that opens the detail.
- Vary small charts by data type (segmented bar, half gauge, thin progress bar, area line). Only show data the app already has. Never invent numbers.
- Controls over maps stay solid, with the existing floating shadow. No blur over maps.

**Theme B screens**
- Background #080810 with one static violet (#3828B0) glow, light Inter headline, plenty of space. This is the only exception to the "no glow" rule. Do not animate it.

## Limits
- Do not change repositories, notifiers, providers, routes, models, SQL, Supabase functions, or `towtrack_shared`, `towtrack_auth` and `towtrack_geo`. If a restyle seems to need that, stop and tell me.
- Do not change the splash screens; that decision is still pending.
- Keep all wording unless it breaks design_rules.md.
- Do not copy ZTRUCT's logo, images or text.
- The working tree has a lot of uncommitted work. Never discard, reset or stash it. Show me `git status` first and ask whether to make a checkpoint commit. If files change while you work, stop, because another session may be editing.
- Work through the screens yourself, one at a time, without parallel agents.

## Quality bar
- Text contrast at least 4.5:1; icons and large text at least 3:1. Recalculate for the new background: the current `muted` grey is too faint directly on #D8D8D8, so use a darker one there.
- Touch targets at least 48px, and 64px for driver actions on an active job.
- Layout survives 200% text size and right-to-left languages. Loading, empty, error and success states are all styled. Reduced motion is respected.
- Put values in towtrack_ui tokens. No hard-coded colours, radii or font sizes in screens.

## Order of work
**Step 1: foundation and pilot**
1. Update tokens, theme and shared components in towtrack_ui, then the gallery screen.
2. Restyle one pilot: the customer home screen.
3. Run `flutter analyze` on the package and all three apps, plus existing tests. Record results from before you start so new problems are clear.
4. Show me screenshots of the gallery and pilot in light and dark mode, then **stop and wait for my approval**.

**Step 2: after approval, one screen at a time**
1. Customer: request tow, active job, payment, receipt, history, vehicles, profile, rating, dispute, incident, signature, chat, notifications, driver profile, login and register.
2. Driver: move `lumina_kit.dart` onto the shared tokens, then home, active job, and the remaining screens.
3. Dispatcher: add towtrack_ui (it does not use it yet), then home, live fleet, job queue, job detail, analytics, and the remaining screens. Check phone and wide layouts.

After each screen, run analyze and the relevant tests, compare before and after, and update the PROGRESS.md table. Report what you checked on a real screen and what you only checked in code. If you cannot run an app, say so.

Start with Step 1: read the files, then give me a short plan listing the files you will change and any conflicts you found.
