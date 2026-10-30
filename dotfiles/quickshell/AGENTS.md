# AGENTS.md — Quickshell Island

> **Design fidelity is a release requirement, not a preference.**
> This file instructs coding agents implementing or modifying the Island UI. Visual details documented below were inspected in the linked Figma file on 2026-10-31. Do not improvise styling.

## 1. Mission and authority

Implement the **Island** as a pixel-accurate, compact, dark Quickshell surface. Preserve the intended type hierarchy, geometry, spacing, radii, icon shapes, colors, states, and alignment in every variant. Functional behavior matters, but visually approximate implementations are **not** complete.

**Island supports three presentation styles: pill, notch, and full-width top bar.** Island names the feature, not a pill-only silhouette. Keep presets and service behavior reusable across these styles; the active style determines the outer surface, screen attachment, positioning, and available width. Do not force notch or full-width top bar layouts into floating, rounded pill geometry.

**Scope of the measurements below:** the inspected measurements describe the pill presentation and its content components. Pill-specific outer widths, heights, radii, outlines, padding, and top-center grouping are not universal requirements for notch or full-width top bar styles. Shared content tokens apply where the corresponding design uses them. Inspect the exact style/state reference before implementing notch or full-width top bar geometry; their dimensions and node IDs are not documented here yet. This scope also applies to the implementation constraints and validation criteria below.

**Primary reference:** [Quickshell Figma — Page 1](https://www.figma.com/design/a5bFxxRgHQZWa7bdLCurPp/Quickshell?node-id=0-1)

Figma source nodes (IDs are stable references within the inspected file):

| Figma node | Purpose |
| --- | --- |
| `1:6` | Base `island` variants: text-only, icon-left, icon-right, icon-both, icon-only |
| `14:138` | `island-zone`: single and double Island arrangements |
| `14:709` | Compact Wi-Fi preset |
| `14:216` | Main `preset` collection: clock, workspace, notification, volume, brightness, search, power, wallpaper |
| `27:1268` | Expanded notification |
| `52:149` | Expanded app/command search (Figma spells it `appseach-expanded`) |
| `81:177` | Expanded power menu |
| `115:164` | Expanded wallpaper picker |
| `70:175` | Search input/result items and hover variants |
| `81:210` | Power action tile normal/hover variants |
| `115:218` | Wallpaper tile variants |
| `137:146` | Button component |
| `134:129` | Monitor previews: 1920×1080 and 1920×1200 |

**Order of precedence for visual decisions:** (1) the exact Figma component/state, (2) the measurements in this document, (3) existing project design tokens/components that produce the same result. Repository conventions govern architecture and tooling but **never justify changing a Figma measurement**. If the design is silent or ambiguous, inspect the exact Figma node; if still unclear, **report the ambiguity** rather than inventing a value.

**Reference versus proposal:** The Figma page includes `Finished`, `Up coming`, and `Preview` areas. Do not treat `Up coming` references as already approved or completed features. The purple canvas outlines/backgrounds of component showcases are Figma organization aids, **not** runtime UI colors.

## 2. Required agent workflow

1. Inspect the existing repository first: entry point, QML/module organization, Quickshell version, Qt version, existing shared theme, icons/assets, state handling, and test commands. **Do not assume the source tree or install new dependencies.**
2. Identify the target presentation style (pill, notch, or full-width top bar), exact Figma node, and variant before changing UI. Read the node's children, bounds, fills, stroke, typography, clipping, and states. Never implement from a vague mental image or infer another style's geometry from the pill reference.
3. Reuse existing components **only if** their effective rendered geometry and style match. Otherwise fix the shared primitive, not each instance independently.
4. Introduce or update **one authoritative set** of Island design constants. No scattered magic numbers or one-off colors in individual presets.
5. Implement the component and its supported states with proper reusable layout and behavior. Keep shell/service logic separate from presentation.
6. Render the actual QML UI, capture screenshots at the reference scale, and compare side-by-side with the corresponding Figma state. Correct mismatches before claiming completion.
7. Report the inspected Figma variant, changed files, actual verification performed, and any unverified differences. Never say “pixel-perfect” without visual verification.

## 3. Exact visual tokens (verified from Figma)

### 3.1 Typography — no substitutions

| Role | Family | Size | Weight | Measured text height | Color |
| --- | --- | ---: | ---: | ---: | --- |
| Compact Island primary label | **Inter** | **14 px** | **700 / Bold** | ~17 px | `#FFFFFF` or explicit state color |
| Expanded notification title | Inter | 14 px | 700 / Bold | ~17 px | `#FFFFFF` |
| Expanded notification body | Inter | 14 px | 400 / Regular | ~17 px per line | `#FFFFFF` |
| Search text / placeholder | Inter | 14 px | 400 / Regular | ~17 px | `#737373` |
| Search result primary | Inter | 14 px | 600 / Semi Bold | ~17 px | `#FFFFFF` |
| Search result secondary | Inter | 12 px | 400 / Regular | ~15 px | `#737373` |
| Power action label | Inter | 12 px | 600 / Semi Bold | ~15 px | `#FFFFFF` |
| Action button label | Inter | 12 px | 600 / Semi Bold | ~15 px | `#FFFFFF` / accent |
| Wallpaper footer/counter | Inter | 12 px | 400 / Regular | ~15 px | `#737373` |

- **No other font, no faux bold, no font auto-scaling, no optical/extra tracking.** Figma text uses letter-spacing **0%** and line-height `AUTO`. The heights above are *observed bounds*, not permission to force inconsistent line heights.
- In QML, use `font.pixelSize` rather than `pointSize`; preserve actual Inter weights **400 / 600 / 700** (Qt equivalents must render correctly). Ensure the installed Inter face/style is actually selected; verify glyph metrics and baseline in screenshots.
- Keep case and punctuation as designed. Do not capitalize, condense, or paraphrase UI copy when implementing a known reference state.
- One-line text must elide rather than leak beyond its bounds. Search-result descriptions and expanded notification bodies must honor the Figma line/wrap behavior. Do not shrink the font to squeeze text.
- Preserve consistent baseline and vertical centering. Account for the difference between QML implicit text size and Figma text bounds; avoid ad hoc `y` offsets used to mask a wrong font.

### 3.2 Approved surface and semantic colors

| Token / use | Exact value |
| --- | --- |
| Island surface (compact and expanded) | `#000000` |
| Island outline, search divider | `#272727` |
| Primary text/icon | `#FFFFFF` |
| Search/power tile default background | `#151515` |
| Search/power tile hover background | `#171717` |
| Muted/secondary text and search icon | `#737373` |
| Muted volume icon and label | `#DB2626` |
| Brightness icon and label | `#F59E0A` |
| Open App foreground | `#D97805` |
| Open App underlying accent background | `#451A03` plus **33% black overlay** |
| Neutral button underlying background | `#171717` plus **20% black overlay** |

- Preserve opacity and compositing order. A combined two-layer fill is **not** equivalent to a random replacement solid unless verified against the Figma render.
- All main Island surfaces have a **1 px `#272727` stroke**. Stroke geometry matters: a 12 px internal padding plus 1 px inset border results in content starting approximately **13 px** from the outer edge.
- The file includes a broad Figma color-variable palette (`white`, `black`, `neutral`, `red`, `amber`, etc.); **do not import or use unrelated palette entries** simply because they exist. Prefer semantic aliases for the exact colors above.
- Do not add gradients, translucent glass, backdrop blur, colored glows, ambient shadows, or theme-based tinting not present in the reference. Inspected Island components show **no drop-shadow effects**.

### 3.3 Radii — exact, not approximately rounded

| Element | Radius |
| --- | ---: |
| Standard 36 px-high compact Island | **18 px** (pill) |
| 36×36 compact icon-only Island | **18 px** (circle) |
| Expanded Island outer surface | **24 px** |
| Power action tile (96×96) | **18 px** |
| Wallpaper thumbnail (170.67×96) | **18 px** |
| Search input / app-result item | **8 px** |
| App icon / notification image | **12 px** |
| Notification action button | **12 px** |

Do not substitute a global border radius. Nested radii must be correct at **every** depth. Clip images, hover backgrounds, and children to their own prescribed rounded bounds without clipping text or icons.

### 3.4 Spacing and icon dimensions

The inspected composition uses meaningful **6, 8, 10, 12, 16, 18, 20 px** increments, but these are **not** permission to freely choose any such increment. Use the *specific* measurement for the target element:

- Compact Island: **36 px high**, **6 px** outer layout padding, **20×20 px** standard icon, **14 px Bold** centered label. With border accounted for, first icon starts about **7 px** from the left and **8 px** from the top. The icon-left text starts at **x=27 px** within a 140 px variant.
- Standard compact widths are variant-dependent: **140 px** for clock/workspace/volume; **160 px** brightness; **220 px** compact notification. **36×36 px** compact Wi-Fi/icon-only variants. Width must correspond to the specific variant, not a universal width.
- Expanded panel: **12 px** padding on all sides, 1 px stroke, 24 px radius. Internal spacing varies by panel: see exact layout specs below.
- In notification expanded content, image is **48×48 px**; image-to-text separation **12 px**; title-to-body separation **6 px**; content-to-button row separation **12 px**; action-button row gap **12 px**.
- Search result: **48 px** row, **6 px** padding, **12 px** gap, **36×36 px** app image with **12 px** radius. Search entry: **32 px** high with 20×20 px search icon.
- Power tile: **96×96 px**, **6 px** padding, **20×20 px** icon, **12 px** spacing from icon grouping to text; five tiles separated by **12 px**.
- Action buttons: **27 px** high in the reference, **6 px** vertical and **18 px** horizontal padding, **12 px** radius, label **12 px Semi Bold**, equal widths within a two-button notification row.
- Icon artwork must match Figma exports, including stroke width, end caps, bounds, and optical centering. The Figma icon collection is largely **20×20 px**, with one visibly **24×24 px** exit icon. Do not replace a vector with an emoji, Unicode glyph, arbitrary icon-font equivalent, or a roughly similar symbol. Reuse exact project assets when proven equivalent; otherwise export the corresponding vector from Figma.

## 4. Component and state geometry

The following dimensions are measured on the **component itself**, in Figma logical pixels. This does **not** imply forcing the same screen-level window size in all circumstances; layout containers must respect per-monitor positioning and actual content bounds.

| State / preset | Overall width × height | Internal composition |
| --- | --- | --- |
| Base compact Island | **140×36** | 18 px radius, 6 px padding, 1 px outline; text-only / left / right / both icon slots |
| Compact icon-only / Wi-Fi | **36×36** | Centered 20×20 px icon, 18 px radius |
| Workspace | **140×36** | Centered text-only compact Island |
| Compact notification | **220×36** | Leading icon + ellipsized primary line |
| Volume / muted volume | **140×36** | 20 px leading icon + primary label; muted uses red icon and red text |
| Brightness | **160×36** | 20 px leading icon + amber label |
| **Expanded notification** | **360×122** | 12 px panel padding; first row image 48×48 + 274 px text column; 12 px row gap; two equal action buttons |
| **Expanded app search** | **480×334** | 12 px panel padding; 32 px input; 1 px divider; five 48 px results separated by 6 px |
| **Expanded power** | **554×122** | 12 px padding; **5 × 96×96** action tiles with **12 px** gaps |
| **Expanded wallpaper** | **720×193** | 12 px padding; 32 px search field; 12 px gap to 96 px thumbnail carousel; 12 px gap to footer |

### Expanded notification (`27:1268`)

- Outer panel `360×122`, radius 24, black, border 1 px, padding 12 px, vertical gap 12 px.
- Content starts around `(13,13)` relative to the outer panel, leaving **334 px** of internal width.
- First row is **334×57**; image **48×48** and text area **274×57**, separated by **12 px**.
- Text column is title **14/700**, then **6 px** gap, then two-line body **14/400** (the Figma text box for body is 34 px high).
- Button row **334×27**, two **161×27** buttons, **12 px** between. `Close` uses neutral background and white text; `Open App` uses orange/brown layered fill and orange label.

### Expanded app/command search (`52:149`)

- Panel `480×334`, padding 12 px, radius 24, 1 px border; content width about **454 px**.
- Search input **454×32** at `(13,13)`; divider at y≈**51**, full content width, stroke `#272727`.
- First result starts at y≈**57**; each row **454×48**; next row begins every **54 px** (48 px height + 6 px gap). Five visible entries in the reference.
- Default row background `#151515`; hovered/selected row `#171717`. **Do not** use a high-contrast gray highlight or a new accent ring.
- Each result: app image 36×36, horizontal gap 12, text column with 14/600 white title and 12/400 `#737373` subtitle, **0 px** between those two text lines.
- Search input uses 14/400 `#737373` placeholder and a 20 px search icon. Use real text-editing focus and keyboard handling, but do not visually change the reference without a specified focus design.

### Expanded power (`81:177`)

- Panel `554×122`, horizontal flow, 12 px padding and 12 px gaps, 24 px outer radius.
- Tile order: **Lock**, **Suspend**, **Log Out**, **Reboot**, **Power Off**.
- Every tile is `96×96` with radius 18; icons 20×20; labels 12/600. Default `#151515`; hovered `#171717`.
- Only the reference tile is highlighted in the example; hover must depend on actual pointer/keyboard selection and must **not** remain hardcoded on Lock.
- Use existing service integrations safely; do not add unrequested shell commands or silently change power-operation semantics.

### Expanded wallpaper (`115:164`)

- Panel `720×193`, 12 px padding, 24 px radius, 1 px border.
- Search row **694×32**. Thumbnail row **694×96**; thumbnails **170.67×96**, radius 18, **12 px** spacing. The five visible tiles are horizontally centered/clipped as a carousel; do not stretch them or show them as an arbitrary grid.
- Selected middle image is fully visible; adjacent images carry a `#171717` overlay at **50%**, and outer images at **75%**, as represented in Figma.
- Footer begins around y≈**165**, 12 px text in `#737373`; filename left and counter/action hint right (example: `3/5 · Enter to apply`). Preserve the alignment.

### Island zone / multi-Island positioning (`14:138`)

- Reference zone is **640×36**, horizontally centered group.
- Single 140×36 Island is placed centered within the zone.
- Two-Island arrangements are a **36×36 compact** and **140×36 standard** Island with **8 px separation**, centered as a group. Order changes in `2island-left` versus `2island-right`.
- Do not keep one island permanently at the monitor center when a second appears, causing group misalignment. Center the **whole group**.
- Preview shows **1920×1080** and **1920×1200** monitors with the Island near the **top center**. Calculate positioning per screen, not using one global desktop coordinate or a fixed x-offset. Precise top offsets must be taken from the chosen preview/state; do not invent them.

## 5. QML / Quickshell implementation constraints

Quickshell is QtQuick/QML-based. **Match the project's installed Quickshell and Qt versions** and their documentation before using APIs. Official references: https://quickshell.org/about/ and https://quickshell.org/docs/ . This section is implementation guidance, not an instruction to rewrite a different existing architecture.

- Reuse Island content and preset behavior across presentation styles. Keep outer surface geometry and placement specific to pill, notch, and full-width top bar styles, extending existing components before adding abstractions. A shared primitive may provide background, border, padding, clipping, and optional icon/text slots, but must not impose pill radii or fixed compact widths on every style. Expanded panels should reuse the applicable style's surface semantics without duplicating inconsistent inline styling.
- Centralize tokens in the project's established QML theme/singleton pattern; avoid creating a parallel theme system if one exists. Name constants semantically (e.g. `islandBg`, `islandBorder`, `textMuted`, `radiusExpanded`) and preserve the exact values above.
- Use `Row`, `Column`, `RowLayout`, `ColumnLayout`, `Repeater`/`ListView`, or existing layout wrappers appropriately. Avoid absolute coordinates for internal dynamic text/rows; reserve measured coordinates for verification, anchoring, or intentionally fixed compositions.
- When a transparent rounded shell window is needed, keep the **window transparent** and draw the rounded surface inside it. Confirm the effective input region matches interactive content; avoid blocking unrelated screen areas.
- Measure in **logical pixels**. Do not use global scale factors or transforms to repair incorrect geometry. Validate fractional physical-pixel rounding at non-1× display scale.
- Set `font.pixelSize`, family and actual face weight explicitly. Use correct `Text` wrap/elide settings; prefer plain text for untrusted shell/application names and notification content.
- Preserve 1 px borders at all scale factors. Beware Qt stroke placement and aliasing; compare effective outer bounds and inset positions, not just `border.width` declarations.
- Use correct image aspect mode and rounded clipping. Do not allow square thumbnails/icons to escape their masks.
- Keep focus, mouse handling, hover, and keyboard activation semantically correct. Do not let mouse areas overlap and steal input from unrelated areas.
- Use state-driven model/preset selection rather than hidden duplicate panels. Limit concurrent expanded Islands to behavior explicitly supported by the project specification.
- Do not introduce animation durations, spring curves, blur, morph geometry or easing as “polish.” **No motion tokens were confirmed from the inspected static Figma components.** If motion is required, get an approved timing/easing reference and verify the intermediate frames.
- Avoid adding third-party UI libraries or new runtime dependencies to implement a primitive that QtQuick already supports.

## 6. Visual validation — mandatory acceptance criteria

**Capture comparison images for all affected variants** against the corresponding Figma node. Do not validate the whole Island using only one expanded screenshot.

**Presentation coverage:** validate every affected supported style: pill, notch, and full-width top bar. Use each style's own reference for outer geometry, screen-edge attachment, content placement, clipping, and input regions. The pill state and viewport matrices below remain relevant for pill changes; validate equivalent supported states for other affected styles without assuming identical dimensions or top-center grouping. A full-width top bar may receive input across its visible interactive surface; transparent unused areas must not block unrelated content.

**Required state matrix (when the relevant functionality exists):** compact text-only, icon-left, icon-right, icon-both, icon-only, clock, workspace, notification compact/expanded, volume normal/muted, brightness, Wi-Fi, app search default/hovered and populated, power default/hovered, wallpaper centered and adjacent states, and both two-Island orders.

**Required viewport matrix:** the Figma preview's **1920×1080** and **1920×1200** layouts. Also verify 1× and the fractional/high-DPI scales supported by the actual environment. At minimum compare the reference at a controlled 1× render before assessing compositor-specific scaling.

For every changed state, check:

1. **Geometry:** outer width/height, top-center anchor, grouping, padding, gap, row positions, icon size, border thickness, radius, clipping and hitboxes. Target **≤1 logical px** positional/geometric variance at the controlled 1× comparison; report any systematic rendering differences rather than silently accepting them.
2. **Typography:** exact Inter face/weight/size, case, baseline, 17/15 px observed text bounds, line wrapping, ellipsis and truncation. No clipping, fake font weight or unexpected wrapping.
3. **Color:** exact hexadecimal values and overlay opacity; screenshot sampling must account for antialiasing only at edges. No invented shadows, glow, blur, outlines or accent colors.
4. **Interaction:** hover/selected change to the **exact** expected surface color; close/open actions and keyboard navigation work; the selected row follows actual state. Verify empty/long text and missing-image fallbacks without breaking the component silhouette.
5. **Responsiveness:** changing monitor size does not shift the group off-center or break other screens; the overlay does not consume the entire top bar's click area; no text/image overflow at supported scale factors.

**Definition of done:** the requested functionality works, the exact affected states have been rendered and compared, all known visual mismatches are resolved or explicitly disclosed, and no unrelated components were restyled. Report screenshots or comparison results, not just “looks good.” If screenshots or a working compositor are unavailable, state **“visual fidelity not verified”** and never claim that the UI matches perfectly.

## 7. Prohibited shortcuts

- **NO** default system font, approximate gray, `border-radius: 20` everywhere, speculative 8 px spacing everywhere, or changing 14 px Bold to 13 px Semi Bold because it “looks close.”
- **NO** hardcoded hover on a particular search result or power action; use genuine component state.
- **NO** generic icon replacements or Unicode symbols in place of Figma vectors.
- **NO** extra animations, shadows, glassmorphism, gradients, colored borders, or large transitions without explicit design evidence.
- **NO** huge transparent clickable windows, screen-global centering coordinates for multi-monitor layouts, or using scaling/transforms to hide bad layout.
- **NO** changing design tokens to compensate for a wrong font, wrong DPR, or a wrong image asset.
- **NO** claiming precise implementation without comparing actual rendered screenshots.

## 8. Agent handoff format

Every Island-related implementation response should concisely include:

- **Target:** presentation styles, Figma node IDs, and UI variants implemented.
- **Changes:** exact source files/components changed and any new tokens/assets.
- **Verification:** viewport/DPR, component states actually rendered, screenshot comparison, and result.
- **Open issues:** any unconfirmed details (e.g. timing, focus appearance), missing assets, environment blockers, or measured deviations.

**Stop and inspect the design whenever a styling choice is not covered here. Strict fidelity takes precedence over inventing a visually plausible answer.**
