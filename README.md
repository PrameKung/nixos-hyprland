# Linux configuration

Personal configs for:

- Hyprland and Hypridle
- Quickshell (application search, lock screen, and polkit authentication)
- Kitty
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
