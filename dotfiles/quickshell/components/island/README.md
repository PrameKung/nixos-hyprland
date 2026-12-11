# Island

Island entry point and shared components, instantiated by `shell.qml`.

```text
island/
├── Island.qml     # Per-screen setup using the selected style and preset
├── Settings.qml   # Reads and watches the root settings.json
├── qmldir         # Settings singleton registration
├── animations/    # Reusable geometry spring
├── components/    # Shared content primitives: labels, buttons, tiles, inputs
├── presets/       # Clock, workspace, notification, volume, search, power, wallpaper
├── styles/        # Pill, notch, and full-width top-bar surfaces and positioning
├── theme/         # Color, Noto Sans Thai typography, and pill geometry singletons
└── services/      # State and system integrations, separate from presentation
```

Reuse the shared icons in `../../assets/icons/` at the Quickshell root.

Keep the `Island.qml` entry point at this directory's root. Reuse presets
across presentation styles. Import `theme` explicitly to use `Colors` and
`Typography`; from a preset, use `import "../theme"`. Assign a role directly,
for example `font: Typography.compactLabel` and `color: Colors.textPrimary`.
Keep text elision, wrapping, and alignment in the consuming component. Preserve
automatic line height and zero extra letter spacing; do not scale fonts.

Follow the repository's `AGENTS.md` for Figma references and visual validation.

Import the Island directory to access `Settings.presentationStyle` (`pill`,
`notch`, or `topbar`) and `Settings.defaultPreset` (`clock`, `notification`, `workspace`, `appsearch`, or `power`).
Edit the root `settings.json` to change these preferences. `Settings.qml` reads
its `island` section and watches for file changes. Missing fields use defaults;
invalid JSON, unsupported versions, or invalid values retain the last valid
preferences and expose `Settings.errorMessage`. Startup defaults are pill/clock.
The reader never writes the file. No settings app is implemented.
The same reader exposes `lockScreen.wallpaperPath` for the lock screen. Set it
in the root `settings.json` to an absolute path, `file:` URL, or path relative
to the Quickshell directory. The image fills the screen with a 36 px blur and
10% black tint. An empty path keeps the transparent background; an unavailable
configured image falls back to black. Changes apply without restarting.
Locking fades the content and wallpaper in while increasing blur over 300 ms
(OutCubic). The date and clock fade in while moving down 24 px into their
resting position; the username and password prompt fade in while moving up
24 px. Successful authentication reverses the transition. The session remains
locked until the exit animation finishes.
`presets/Clock.qml` provides a live, minute-updating 12-hour clock label based on
Figma `14:215`. The host style supplies its bounds, padding, and surface. It is
loaded by `Island.qml`.

`components/Preset.qml` defines `compactContent`, `normalContent`, and
`expandedContent` as optional visual Component slots. Supplying a slot declares
support for that state. Set `requestedState` to select one; `effectiveState`
falls back to normal, then compact, then expanded when unavailable. With no
slots, the preset is empty. Only the active slot is instantiated.
Optional `leftIcon` and `rightIcon` visual Component slots reserve 20×20 px each,
vertically centered beside the content with no extra gap, as in Figma `1:6`.
Omitted icons reserve no space. Both slots apply across content states; bind them
to `effectiveState` if a preset only needs icons in particular states. Supply
exact shared SVG assets through `Image` components; the template adds no artwork.
Expanded content owns the full content area; the normal left/right icon slots
are unloaded in that state. Pill expanded panels use 12 px padding plus the
1 px border and a 24 px radius from Figma `27:1268`.
`stateRequested(targetState)` and `dismissRequested()` let content request an
action from a future controller; the template does not change state itself.
Optional `compactSize`, `normalSize`, and `expandedSize` expose outer-size hints
through `preferredSurfaceSize`. A zero hint leaves sizing to the style and uses
natural content size; explicit hints suppress natural implicit size negotiation
to avoid Loader feedback loops. Clock supplies normal content only.
Production expanded panel layouts remain future work.

`services/IslandController.qml` is the shared runtime event handler. Import
`services` and call `IslandController.showPreset("notification", "normal", 2000)` to show
a preset for two seconds; omit the duration (or use zero) to keep it open.
The newest explicit event replaces the previous one. `setState("expanded")`
handles state requests and cancels automatic dismissal during interaction.
`dismiss()` returns to the configured default preset in normal state.
Invalid presets, unsupported style/state combinations, and invalid durations
are rejected with `false`. Clock and workspace only support normal; notch excludes compact;
top bar excludes expanded. Style changes normalize unavailable states to normal.
`currentPreset`, `currentState`, and `isTransient` expose runtime status.
Island binds every screen's preset to this state and routes `stateRequested`
and `dismissRequested` signals to the controller. Queueing and priority are not implemented; the handler never edits user settings.

`presets/Workspace.qml` follows Figma `14:529` with a centered Noto Sans Thai 14 px Bold
label such as `Workspace 4`. `WorkspaceSource` reads the active workspace for
each preset's screen from Hyprland, using its name for named workspaces. Without
a screen it follows the focused workspace. Set `island.defaultPreset` to
`"workspace"`, or call `IslandController.showPreset("workspace", "normal", 2000)`.
Hyprland `workspacev2` events show the workspace preset for two seconds, then
return to the configured default. Repeated changes restart the timeout.
Set `island.workspaceDisplayDurationMs` in `settings.json` to configure that
duration in milliseconds (default 2000; positive integer up to 2147483647).
File edits apply to the next workspace event; an existing timeout keeps its
current duration. Invalid values retain the last valid settings.
Expanded panels are preserved. The event is shared across screens; each screen
continues to show its own workspace. Initial monitor loading does not show a popup.

### Notifications

Set `island.defaultPreset` to `"notification"` to show the Figma notification
preview. Pill uses the 220×36 preview from Figma `14:534` and the 360×122
expanded panel from `27:1268`. Notch uses its existing surface. Topbar supports
the preview.

Click the preview to expand it on pill or notch. Clicking outside on Hyprland
or choosing either preview button returns to the compact notification. The
expanded content keeps its 334×96 layout throughout the surface resize.

Quickshell also serves the desktop notification D-Bus interface. Incoming
notifications temporarily show this preset from any default preset. It displays
the latest message and uses the sender's timeout, with five seconds as the
default and zero for a notification that stays open until dismissed or replaced.
Close dismisses the message. Open App switches to the sender's existing
Hyprland workspace when the app can be matched and invokes the notification's
default action when available. With no active message, selecting
`notification` shows the Figma preview. Run one desktop notification server
per session.

`animations/PresetTransition.qml` defines a reusable spring: spring 4,
damping 0.4, mass 0.8, epsilon 0.25. Pill and notch apply it to their inner
surface's implicit width and height, following the approach in commit `6c68b17`.
Their transparent windows span the available screen; the input mask follows only the centered visible
surface, keeping transparent space outside it available to applications.
Both dimensions use the same spring; top bar stays fixed. All styles' exclusive zones stay
at 36 px during expansion.
Hyprland's Island layer animation remains disabled.

`components/Preset.qml` uses `animations/TextFade.qml` to fade incoming
preset content in over 240 ms when switching presets or states. The fade covers
labels, icons, and controls across all three presentation styles. Outgoing
content unloads immediately, and the surface resize retains its spring.
Clock and workspace update their labels immediately while visible.

`styles/Pill.qml` provides the compact panel window with a rounded input region.
Set its `screen` and `contentComponent` (for example `Component { Clock {} }`).
It defaults to 140×36 and an 8 px top margin from previews `1:2` and `1:3`.
Its exclusive zone is 36 px; the compositor accounts for the 8 px top margin.
`compactWidth` allows variant-specific widths. Expanded panels and two-Island
grouping are not implemented yet.

`Island.qml` creates one selected style per connected screen and loads the clock preset
from `Settings.defaultPreset`. Screen changes update the instances automatically.
Changing `Settings.presentationStyle` replaces each screen's window.
`shell.qml` imports this directory and instantiates `Island {}`.

Notch and top bar are user-approved concepts, not Figma implementations.
`styles/Notch.qml` has a 140×36 body attached at top center, with approved 12 px
outward curves joining the screen edge (adding 12 px on each side at the top),
18 px bottom corners, a black surface, and a 1 px outline. It reserves 36 px of
desktop space. `styles/TopBar.qml` spans the screen at 36 px high by default with square corners,
a black surface, and a 1 px bottom divider. It reserves 36 px of desktop space.
Both use a centered clock and 7 px content insets. Their constants are separate
from the pill measurements in `Geometry.qml`.

Keep shared surface, border, padding, and icon measurements in `theme/Geometry.qml`.
Preset state dimensions belong directly in each preset's `compactSize`,
`normalSize`, and `expandedSize`. Clock and workspace declare their own 140×36
normal size; adjust `Workspace.qml` to change only workspace width.
Notification-specific measurements live in
`components/notification/NotificationGeometry.qml`, beside their consumers.

`Geometry` contains compact pill measurements from Figma `1:6` and grouping
measurements from `14:138`, in logical pixels. Its `pill` prefix limits those
values to that presentation. The content inset includes padding plus the border;
do not add the border a second time.

### Application search

The `appsearch` preset supports the expanded app-search layout (`52:149`,
result rows `70:175`): 480×334 in pill mode, five visible 48 px results,
Noto Sans Thai text, and the existing search SVG. Results come from Quickshell's
`DesktopEntries`, match all query words against names, descriptions and keywords,
and launch through the desktop entry's `execute()` method.

With this configuration running, open or toggle it using:

```sh
qs ipc call islandSearch open
qs ipc call islandSearch toggle
```

For a shell launched from another path, add `-p /path/to/quickshell` after `ipc`.
Type to filter, use Up/Down or Tab/Shift+Tab to select, Enter to launch, and
Escape to dismiss. Hover and clicking also select/launch. Opening clears the
previous query. Losing keyboard focus or switching workspaces dismisses expanded
search and power menus; workspace changes then show the normal workspace popup.
Pressing Super also dismisses these menus so compositor shortcuts such as
Super+Tab can open overview without leaving an expanded Island behind.

Pill and notch support expanded search. Topbar retains its no-expanded policy,
so its IPC open returns false. `appsearch` can also be selected as the default
preset in `settings.json`; click its normal label to expand on pill/notch.
Only the first screen's expanded search requests keyboard focus.
Hyprland's Alt+Space binding toggles this search through `islandSearch` IPC.

Super+V toggles clipboard history through `islandClipboard` IPC in pill and
notch styles. Type to filter the history, use the arrow keys to select a row,
and press Enter to copy the entry back to the clipboard. Type `>clear` and
press Enter to delete all saved entries. Image entries show
a taller preview. Other entries show the description provided by `cliphist`.
Hyprland starts `wl-paste --watch cliphist store` to record the clipboard's
preferred offered format. Super+Shift+V toggles window floating.

Figma MCP was rate-limited during implementation; geometry follows the inspected
measurements in `AGENTS.md`. Exact placeholder copy and a fresh visual comparison
remain unverified. App icons and descriptions use installed desktop entry data.

### Wallpaper picker

Run `qs ipc call islandWallpaper toggle` in pill or notch style. The picker
scans `~/Pictures/wallpapers` recursively. Set `island.wallpaperDirectory` in
`settings.json` to use another absolute path.

Type to filter by filename. Scroll over the thumbnails or use Up and Down
to browse. Left and Right also browse while the search field is empty.
Click any thumbnail or press Enter to apply a wallpaper to all outputs using
`awww`.
After the wallpaper is applied, the picker saves its path to
`lockScreen.wallpaperPath` in `settings.json` and Wallust regenerates the
Kitty and Starship colors from the same image. Press Escape to close the picker.

### Power menu

Open or toggle the power menu in the running configuration:

```sh
qs ipc call islandPower open
qs ipc call islandPower toggle
qs ipc call islandPower close
```

For an explicitly selected configuration use `qs ipc -p /path/to/quickshell call
islandPower open`. The `power` preset can also be selected in `settings.json`;
click its normal label to expand. Pill uses the 554×122 reference (`81:177`);
notch uses its existing surface. Topbar keeps its existing no-expanded policy,
so opening the menu there returns false.

Left/Right, Tab/Shift+Tab, and pointer movement select an action. The highlight
slides between tiles. Lock is selected initially. Enter, Space, or a click
activates Lock, Suspend, or Log Out. Reboot and Power Off require a 700 ms
hold with the same inputs. Releasing early cancels the hold. Escape and
outside clicks dismiss the menu. The exact Figma reference leaves
unselected tiles unfilled, overriding the general default-tile color guidance.
The existing lock, moon, exit, rotate, and power SVGs are reused.

Lock invokes the shell's existing session lock directly. Suspend calls
`systemctl suspend` and relies on the configured hypridle before-sleep lock
hook. Log Out calls `hyprctl dispatch exit`; Reboot and Power Off call
`systemctl reboot` and `systemctl poweroff`. Activation immediately performs
the selected action, without a confirmation dialog. No keybindings are changed.

Validation: Quickshell 0.3.0 loaded the preset and controller in an isolated
offscreen process. Default and selected expanded pill content rendered at
554×122, DPR 1; the selected render was compared visually with Figma `81:177`.
Full desktop viewport, notch/topbar, fractional-DPR, focus/input behavior and
system actions were not tested. No desktop reload was performed.

### Search content cache

`Island.qml` owns one lazy `SearchContentCache` per screen and supplies it to
`AppSearch`. The first expansion loads the search body; later expansions attach
the same instance to the new preset. Closing parks it invisibly in the window,
retaining its layout and graphics resources without keyboard focus or input.
Other presets, including power, still unload normally. Removing a screen releases
its cache; style changes reuse it. Topbar does not create expanded search content.

IPC and label-click opening clear the query. Each attachment resets selection and
scroll position and restores input focus on the primary screen. The cached model
remains bound to `ApplicationSearch.results`, including while hidden. Application
additions, atomic replacements, and removals update it through `DesktopEntries`.
Quickshell 0.3.0 watches application directories rather than individual files;
in-place desktop-file edits may wait for a directory change to refresh.

Two paired Wayland runs, reversing execution order, measured six warmed search
open/close cycles per implementation: about 397 ms CPU/cycle recreated versus
153 ms cached (61% lower), with resize animation off and normal clock fades on.
Power remained uncached; its timings varied between runs. Final PSS differences
were about 0.4–2.2 MiB in those pairs, not a fixed memory cost.

Runtime checks covered reopening, focus release/restoration, selection/scroll
reset, filtering, content dismissal, application-list changes, style switches,
topbar rejection, and rapid open/close. Pill and notch screenshots were inspected
at 2560×1600, scale 1.25. Actual keyboard events, multiple monitors, the 1× viewport
matrix, and Figma visual fidelity were not verified. No live config was installed.

### Resize animation

Power tiles keep their natural row width and stay horizontally centered during
the morph. Cached search uses its host's preferred content width and centers
within the animated viewport. This keeps both reveals centered without changing
the shared preset layout or the alignment of text within either component.

Pill and notch animate width and height using the existing shared spring in
`animations/PresetTransition.qml`. Search caching retains that motion. The CPU
figures above were measured with resize animation disabled and do not describe
the combined animation-plus-cache cost. Topbar and text fades are unchanged.
Earlier animated diagnostics for input-mask rebuilding, outline rebuilding, and
smaller backing windows produced no meaningful CPU savings; none were retained.
