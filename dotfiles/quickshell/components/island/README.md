# Island

Folder scaffold for the Island feature. No runtime components are wired into
`shell.qml` yet.

```text
island/
├── components/    # Shared content primitives: labels, buttons, tiles, inputs
├── presets/       # Clock, workspace, notification, volume, search, power, wallpaper
├── styles/        # Pill, notch, and full-width top-bar surfaces and positioning
├── theme/         # Authoritative color and Inter typography singletons
└── services/      # State and system integrations, separate from presentation
```

Reuse the shared icons in `../../assets/icons/` at the Quickshell root.

Keep the future `Island.qml` entry point at this directory's root. Reuse presets
across presentation styles. Import `theme` explicitly to use `Colors` and
`Typography`; from a preset, use `import "../theme"`. Assign a role directly,
for example `font: Typography.compactLabel` and `color: Colors.textPrimary`.
Keep text elision, wrapping, and alignment in the consuming component. Preserve
automatic line height and zero extra letter spacing; do not scale fonts.

Follow the repository's `AGENTS.md` for Figma references and visual validation.
