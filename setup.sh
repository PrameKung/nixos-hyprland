#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source_dir="$repo_dir/dotfiles"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
dry_run=false
all=false
selected=()

usage() {
  cat <<'EOF'
Usage: ./setup.sh [--dry-run] <app> [app ...]
       ./setup.sh [--dry-run] --all

Install or update configurations in $XDG_CONFIG_HOME (default: ~/.config).
Existing files are overwritten; destination-only files are kept.
Back up personal changes before applying. Applications are not reloaded.

Examples:
  ./setup.sh --dry-run hypr
  ./setup.sh hypr quickshell
  ./setup.sh starship.toml
  ./setup.sh --all
EOF
}

if (( $# == 0 )); then
  usage
  exit 0
fi

for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=true ;;
    --all) all=true ;;
    -h|--help) usage; exit 0 ;;
    -*) printf 'Unknown option: %s\n' "$arg" >&2; exit 1 ;;
    *) selected+=("$arg") ;;
  esac
done

if "$all"; then
  if (( ${#selected[@]} > 0 )); then
    printf 'Choose --all or individual apps.\n' >&2
    exit 1
  fi
  for source in "$source_dir"/*; do
    selected+=("${source##*/}")
  done
fi

if (( ${#selected[@]} == 0 )); then
  usage >&2
  exit 1
fi

# Validate every selection before copying anything.
for name in "${selected[@]}"; do
  if [[ "$name" == */* || "$name" == .* || ! -e "$source_dir/$name" ]]; then
    printf 'Unknown configuration: %s\n' "$name" >&2
    exit 1
  fi
done

for name in "${selected[@]}"; do
  source="$source_dir/$name"
  destination="$config_dir/$name"

  if [[ "$name" == zsh ]]; then
    printf '%s/.zshrc -> %s/.zshrc\n' "$source" "$HOME"
    printf '%s/syntax-highlighting.zsh -> %s/syntax-highlighting.zsh\n' \
      "$source" "$destination"
    if ! "$dry_run"; then
      mkdir -p -- "$destination"
      cp -- "$source/.zshrc" "$HOME/.zshrc"
      cp -- "$source/syntax-highlighting.zsh" "$destination/syntax-highlighting.zsh"
    fi
    continue
  fi

  printf '%s -> %s\n' "$source" "$destination"
  if "$dry_run"; then
    continue
  fi
  if [[ -d "$source" ]]; then
    mkdir -p -- "$destination"
    cp -R -- "$source/." "$destination/"
  else
    mkdir -p -- "$config_dir"
    cp -- "$source" "$destination"
  fi
done
