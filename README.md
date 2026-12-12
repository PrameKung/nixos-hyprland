# Linux configuration

Personal configs for:

- Hyprland and Hypridle
- Quickshell (application search, lock screen, and polkit authentication)
- Kitty
- Wallust (wallpaper-based Kitty and Starship colors)
- Neovim (LazyVim)
- Starship
- Zsh syntax-highlighting colors

Use `setup.sh` for first installation and later updates:

```sh
./setup.sh --dry-run --all  # Preview destinations
./setup.sh --all           # Install or update all configurations
./setup.sh hypr            # Install or update one application
./setup.sh hypr quickshell # Or select several
./setup.sh starship.toml   # Individual configuration file
```

Back up existing configs first: matching files are overwritten, while files only
in the destination are kept. The script uses `~/.config/`, or `XDG_CONFIG_HOME`
when set, and works from any directory. It does not reload applications.

Install the applications separately and adjust the Hyprland monitor settings for
your machine before copying them.

## Wallpaper colors

Wallust uses a dark palette with contrast checking. It writes Kitty colors to a
separate file and generates Starship's prompt configuration with the same layout.
Install the configuration when ready:

```sh
./setup.sh --dry-run wallust kitty starship.toml
./setup.sh wallust kitty starship.toml
wallust run /absolute/path/to/wallpaper.jpg
```

Use your wallpaper tool to set the desktop wallpaper. Kitty loads the generated
palette when it starts. Kitty 0.47 and later also reload their configuration
automatically when the included palette changes. Use `Ctrl+Shift+F5` for a manual
reload. The configured background opacity is 0.85.

`wallust --skip-sequences run /path/to/wallpaper.jpg` skips Wallust's direct
terminal updates. Kitty can still pick up the generated file automatically.

The template targets in `dotfiles/wallust/wallust.toml` default to
`~/.config/kitty/wallust.conf` and `~/.config/starship.toml`. If you use a custom
`XDG_CONFIG_HOME`, change these targets to absolute paths under that directory.
If `STARSHIP_CONFIG` is set, use that path for the Starship target instead.
Edit files in `dotfiles/wallust/templates/` to change generated settings.
Wallust overwrites the installed Starship config on each run; keep prompt changes
in its template and update `dotfiles/starship.toml` for the standalone fallback.
Starship shows the new colors on the next prompt. After reinstalling the fallback
with `setup.sh`, rerun Wallust to restore wallpaper colors.
Hyprland's invisible borders and Quickshell's fixed design colors are unchanged.

## Command highlighting

Enable `zsh-syntax-highlighting` in the separate NixOS configuration, then install
the styles with `./setup.sh zsh`. Replace the existing syntax-highlighting styles
and plugin-loading block at the end of `~/.zshrc` with:

```zsh
source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/syntax-highlighting.zsh"
```

Keep this after other widget plugins, including autosuggestions. Open a new shell
to apply it. Valid commands use terminal green (color2), and unknown commands use
terminal red (color1) with bold text. Other syntax colors also follow Kitty's
Wallust palette; no extra generated Zsh file is needed. A grayscale wallpaper
palette produces grayscale highlighting rather than literal green and red.
