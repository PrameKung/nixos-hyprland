# Linux Configuration Context

## Goal

Keep personal desktop and editor configurations modular, readable, and easy to reuse. Prefer small files with clear responsibilities and explicit imports, following the same principles as the NixOS configuration repository.

## Repository Structure

`dotfiles/` mirrors paths under `~/.config/`:

```text
dotfiles/
├── hypr/             # Hyprland and Hypridle
│   └── modules/      # Settings, bindings, autostart, animations, monitors
├── quickshell/       # Desktop shell
│   ├── shell.qml
│   ├── components/  # UI features and shared components
│   └── assets/      # Icons and other static assets
├── kitty/           # Terminal configuration
├── nvim/            # LazyVim configuration
└── starship.toml     # Shell prompt
```

## Design Principles

- Keep each application's configuration in its own directory.
- Give each module or component one clear responsibility.
- Extend existing modules before adding new abstractions.
- Keep imports explicit and preserve the existing file structure.
- Keep machine-specific settings, such as monitor layouts, easy to identify and adjust.
- Keep package installation and system services in the separate NixOS repository.
- Follow the formatting and naming conventions of nearby files.
- Keep documentation short and practical.

## Guidance for Agents

- Edit repository files under `dotfiles/`; change live files in `~/.config/` only when requested.
- Inspect related imports and callers before changing a shared component.
- Keep changes focused on the requested application or feature.
- Preserve existing keybindings and behavior unless the task calls for changing them.
- Do not add credentials, caches, logs, session data, or temporary backups.
- Update the README when installation instructions or included applications change.
- Run relevant checks when available and report what was verified. Distinguish static checks from testing in a running desktop session.
- Do not reload the desktop, restart applications, or install configurations unless requested.
