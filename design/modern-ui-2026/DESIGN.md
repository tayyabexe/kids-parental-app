# Modern UI reference (from three Instagram posts)

Captured 2026-12-25. All 25 slides were viewed. Files: `tokens.css` (variables), `preview.html` (working example).

Reliability: hex colours were sampled from screenshots. Fonts are visual matches, because the posts do not name them. Radii, spacing and sizes are estimates.
Slide text and prompts are summarised in our own words. Take the style, not the artwork, logos or copy.

## Which theme to use
| Need | Theme |
|---|---|
| Dashboard, admin, monitoring app | A, main reference |
| Landing page or AI product hero | B |
| Campaign banner or social post | C |

## Post 1: ZTRUCT dashboard, @sogaso (8 slides) - PRIORITY
https://www.instagram.com/p/DhNxKRNneHD/
Concept: construction monitoring that combines live site data, AI safety checks and a 3D digital twin.

| Slide | Shows |
|---|---|
| 1 | Angled close-up of safety and equipment cards |
| 2 | Left half: header, 3D building, progress card |
| 3 | Right half: metric cards |
| 4 | Close-up of progress card and radial menu |
| 5 | Full dashboard on a monitor |
| 6 | Closer left half |
| 7 | Closer right half |
| 8 | Contact slide: dribbble.com/sogasoux, sogaso.design@gmail.com |

### Screen contents
- **Header:** logo; project selector (Central Tower-Phase 2); date and time (Dec 11, 2026, 14:18); real-time latency (18 ms); AI search field; alerts; notifications (2); settings; avatar.
- **Left rail:** six round icon buttons, active one solid black.
- **Title row:** page title, then 28.4 C, 18 km/h wind, 82 dB. Filter button at right.
- **3D view:** 3D/2D switch, level filter, zoom in, zoom out, rotate, fullscreen. The model is pale grey with blue marking structure. A glass radial menu sits on top: layers in the centre, with helmet, workers, barrier and shield icons around it.
- **Structural progress:** 68.4%, 8 of 12 levels, segmented bar.
- **Environment:** temperature 28.4 C (dot matrix), wind 18 km/h (offset bars), noise 82 dB (waveform), PM2.5 24 ug/m3 (area line).
- **Executive summary:** security 94.8%, workers 142/146, machinery 81.8%, risks 6.
- **Protective equipment (AI Vision):** 97.2% overall; helmets 99.3, vests 98.5%, harness 92.4% (flagged to verify), footwear 98.6%.
- **Equipment:** Tower crane 02, operational, 2.4 t load, 24 m radius. Excavator 04, operational, Zone B, 4 h 32 min. Freight elevator 01, maintenance, next inspection 12 Dec 08:00.

### Visual system
- **Colour:** grey canvas `#d8d8d8`, white cards, one black card, one cobalt card `#1442bc`, pale teal `#a2ccd0` for data, orange `#eb6b20` only where someone must act.
- **Type:** light geometric sans with single-storey "a". Closest free match: **Urbanist** 300-500. Hierarchy comes from size, not bold.
- **Shape:** cards about 28px radius, everything else pill or circle. No visible borders or heavy shadows.
- **Layout:** bento grid with tight, equal gaps of about 10px. Visual on the left half, data on the right.
- **Icons:** thin line icons inside circles. Equipment drawn as fine wireframes.
- **Repeated card pattern:** icon circle, title, status badge, small grey label, larger value, optional arrow button.

### Fix when building it
- The post's pale grey small text is hard to read. `tokens.css` uses a darker grey.
- White on the orange is low contrast. Use dark orange text on `--alert-soft`.
- A commenter noted that the harness "verify" flag deserves more emphasis, as it is the one item needing action. Good advice.

## Post 2: UI resources, @suraj.dsgn (7 slides)
https://www.instagram.com/p/DhN0xNBCJTV/
Slide 1 is the cover; slide 7 asks for a "Link" comment and promotes an eBook. No comment was posted: the links below were found separately and all load.

| Slide | Tool | Use it for | Figures shown in the post |
|---|---|---|---|
| 2 | [Awesmos](https://awesmos.com) | Animated React components, page sections, gradients | 150 components, 40 blocks, 30 gradients, 42 heroes, 20 templates |
| 3 | [OrbUI](https://orbui.dev) | Animated AI interfaces: agent states, orbs, chat | 293 components, 25 free |
| 4 | [Bencho](https://bencho.dev) | Interactive React components and micro-interactions | 19,875 users claimed |
| 5 | [BoardUI](https://www.boardui.com) | React dashboards. Stack: Tailwind 4, React Aria, TanStack Table | 105 components, 19 charts, 20 Pro templates, 400+ tokens |
| 6 | [Hover.dev](https://www.hover.dev) | Animated React, Tailwind and Motion components | 30,000+ users claimed |

All five mix free and paid items; check the licence before use. **BoardUI is the best fit for Theme A.**

### Visual system
- Near-black `#080810` with fine grain and one large blurred glow: violet `#3828b0`, lilac `#868fba`, white. The cover also adds yellow-green.
- Neutral sans, closest match **Inter** 300-400, tight tracking, one word in semibold for emphasis.
- Each slide: large rounded screenshot, centred name, two-line grey description. Lots of empty space.

## Post 3: New Year 2027 posters, @tamzidul_rahman_riyad (10 slides)
https://www.instagram.com/p/DhSvczQEq-G/
Full project (20+ concepts, not reviewed): https://www.behance.net/gallery/259704563/New-Year-2027-Conceptual-Design
Odd slides are posters; the slide after each one shows its raw image and prompt.

| Slides | Idea | Palette |
|---|---|---|
| 1-2 | A white road bends into "2027" with a tiny cyclist on it | Blue, white, yellow |
| 3-4 | Flower petals form "2027" while "6" petals fall | Lavender, purple, charcoal |
| 5-6 | Marbles hold the digits; the "6" is knocked out | Desaturated photo, teal, red |
| 7-8 | A paper kite shaped as "2027" | Sky blue, primary colours |
| 9-10 | A child blows old paper digits away | Blue, orange |

### Workflow shown
1. Write the prompt (Claude icon).
2. Generate the image on plain light grey (Gemini icon), so it cuts out cleanly.
3. Write the headline (ChatGPT icon).
4. Add gradient and type in Photoshop.

### What the prompts have in common
3:4 ratio; plain grey background; one subject; exact pose and camera angle; how each digit is formed; material and texture; light direction; space left for text; no text, logo or watermark. The last one also gives a hex code per digit.

Reusable template:
> 3:4 image of [subject] on flat light grey. The digits [number] are formed from [material]. Camera: [angle]. Light: soft, from [direction]. Subject fills [percent] of the frame, with empty space at [side]. No text, logos or watermark.

### Visual system
- **Colour:** soft vertical gradient plus one accent. Blue `#4f6bd9` to `#22388d` with yellow `#fef165`; or `#99abf7` to `#f1eeff` with purple `#b465db`.
- **Type:** clean grotesque, regular weight, tight tracking and leading; accent words in semibold colour. Exact font unknown (its "y" is unusual). Use **Inter** or **Instrument Sans**. Tiny footer headings use a squared techno face.
- **Layout:** small nav-style labels on top, one hero object, three-line headline beside it, four tiny credit columns at the bottom.

## Why all three look modern
1. One strong accent on a neutral or single-hue base.
2. Light type at large sizes, with tight tracking.
3. One focal object and generous empty space.
4. Large radii and pills, almost no borders.
5. Depth from light, blur and layering, not drop shadows.
6. Data shown with varied small charts, not repeated bar charts.
7. Colour carries meaning: orange means act.

## Using it in a project
1. Copy `tokens.css` and load Urbanist and Inter (`preview.html` has the font link, plus extra candidates you can drop).
2. Pick one theme. Do not mix all three on a screen.
3. Build the shared card first, then the grid.
4. Limit each screen to one cobalt and one black card.
5. Collapse to one column below 760px, check text contrast, and respect reduced-motion settings.
