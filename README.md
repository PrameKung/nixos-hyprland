# Linux configuration

Personal configs for:

- Hyprland and Hypridle
- Quickshell (application search, lock screen, and polkit authentication)
- Kitty
- Wallust (wallpaper-based Kitty colors)
- Neovim (LazyVim)
- Starship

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

Wallust uses a dark palette with contrast checking and writes Kitty colors to a
separate file. Install the configuration when ready:

```sh
./setup.sh --dry-run wallust kitty
./setup.sh wallust kitty
wallust run /absolute/path/to/wallpaper.jpg
```

Wallust changes terminal colors; it does not set the desktop wallpaper. Use your
wallpaper tool separately. Newly opened Kitty windows load the generated palette;
use Kitty's `Ctrl+Shift+F5` to reload its configuration in an existing window.
Its configured background opacity remains 0.85. To generate files without updating
running terminals, use `wallust --skip-sequences run /path/to/wallpaper.jpg`.

The template target in `dotfiles/wallust/wallust.toml` defaults to
`~/.config/kitty/wallust.conf`. If you use a custom `XDG_CONFIG_HOME`, change that
target to the absolute path of your Kitty configuration directory before installing.
Edit `dotfiles/wallust/templates/kitty.conf` to change the generated settings.
Hyprland's invisible borders and Quickshell's fixed design colors are unchanged.
