# History
# Keep command history across terminal sessions for autosuggestions.
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt append_history
setopt share_history
setopt hist_ignore_dups

# Treat path separators as word boundaries for Ctrl+Arrow and Ctrl+Backspace.
WORDCHARS=${WORDCHARS//\//}

# Prompt
# Customize Starship in ~/.config/starship.toml.
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# Aliases
# Show detailed directory listings with file-type icons.
if (( $+commands[eza] )); then
  export EZA_COLORS='di=1;38;5;111:fi=38;5;252:ln=38;5;116:or=38;5;210:ex=38;5;150:sc=38;5;183:im=38;5;217:vi=38;5;216:do=38;5;222:co=38;5;210:ur=38;5;245:uw=38;5;245:ux=38;5;245:ue=38;5;245:gr=38;5;245:gw=38;5;245:gx=38;5;245:tr=38;5;245:tw=38;5;245:tx=38;5;245:su=38;5;245:sf=38;5;245:sn=38;5;180:sb=38;5;244:da=38;5;243:uu=38;5;250:un=38;5;244:gu=38;5;245:gn=38;5;244:xx=38;5;240'
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza --long --icons=auto --group-directories-first --group --links --no-user --time-style=relative'
  alias la='eza --long --all --icons=auto --group-directories-first --group --links --no-user --time-style=relative'
fi

# Plugins
# Load autosuggestions before syntax highlighting so highlighting can wrap widgets.
autosuggestions_plugin=/run/current-system/sw/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
if [[ -r "$autosuggestions_plugin" ]]; then
  source "$autosuggestions_plugin"
fi
unset autosuggestions_plugin

# Load wallpaper-aware highlighting after the widget plugins.
source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/syntax-highlighting.zsh"

# Helpers
strata() {
  LD_LIBRARY_PATH="/run/opengl-driver/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" command strata "$@"
}

codex-personal() {
  env CODEX_HOME="$HOME/.codex-personal" codex "$@"
}
