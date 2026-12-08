# Taylor Swift: The Eras Collection - terminal greeting and prompt.
# Sourced from ~/.zshrc (one line added by install.sh, before your own
# fastfetch block). Does nothing unless an era theme is active.
#
# Greeting modes (eras greeting full|line|off):
#   full  the Eras fastfetch card, once per terminal window
#   line  a single "Welcome to your next era." line
#   off   nothing

() {
  local state=${XDG_STATE_HOME:-$HOME/.local/state}
  local conf=${XDG_CONFIG_HOME:-$HOME/.config}/taylor-eras
  local slug
  slug=$(<"$state/omarchy/current/theme.name" 2>/dev/null) || return 0
  [[ $slug == taylor-swift* ]] || return 0

  # Era prompt: lavender prompt, pink git branch, gold directory.
  [[ -r $conf/starship.toml ]] && export STARSHIP_CONFIG=$conf/starship.toml

  [[ -o interactive && -z $FASTFETCH_SHOWN && -z $NVIM && $TERM_PROGRAM != vscode ]] || return 0
  local mode=full
  [[ -r $conf/config ]] && mode=$(sed -n 's/^GREETING=//p' "$conf/config" | tail -1)
  case ${mode:-full} in
    full)
      export FASTFETCH_SHOWN=1
      command -v fastfetch >/dev/null && fastfetch --config "$conf/fastfetch.jsonc"
      ;;
    line)
      export FASTFETCH_SHOWN=1
      print -P "%F{magenta}✦%f %B%F{blue}Welcome to your next era.%f%b %F{yellow}$(eras current --pretty 2>/dev/null)%f"
      ;;
    off)
      export FASTFETCH_SHOWN=1
      ;;
  esac
}
