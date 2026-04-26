#!/usr/bin/env bash

envvar_value() {
  tmux showenv -g "$1" | cut -d '=' -f 2-
}

tmux_option_or_fallback() {
  local option_value
  option_value="$(tmux show-option -gqv "$1")"
  if [ -z "$option_value" ]; then
    option_value="$2"
  fi
  echo "$option_value"
}

FLOAX_WIDTH=$(envvar_value FLOAX_WIDTH)
FLOAX_HEIGHT=$(envvar_value FLOAX_HEIGHT)
FLOAX_BORDER_COLOR=$(envvar_value FLOAX_BORDER_COLOR)
FLOAX_TEXT_COLOR=$(envvar_value FLOAX_TEXT_COLOR)
CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FLOAX_CHANGE_PATH=$(envvar_value FLOAX_CHANGE_PATH)
FLOAX_SHELL_COMMANDS=$(envvar_value FLOAX_SHELL_COMMANDS)
FLOAX_TITLE=$(envvar_value FLOAX_TITLE)
source "$CURRENT_DIR/title.sh"
FLOAX_SESSION_NAME=$(envvar_value FLOAX_SESSION_NAME)
DEFAULT_SESSION_NAME='scratch'
FLOAX_BIND_SNAP_LEFT=$(envvar_value FLOAX_BIND_SNAP_LEFT)
FLOAX_BIND_SNAP_DOWN=$(envvar_value FLOAX_BIND_SNAP_DOWN)
FLOAX_BIND_SNAP_UP=$(envvar_value FLOAX_BIND_SNAP_UP)
FLOAX_BIND_SNAP_RIGHT=$(envvar_value FLOAX_BIND_SNAP_RIGHT)
FLOAX_BIND_SNAP_CENTER=$(envvar_value FLOAX_BIND_SNAP_CENTER)
FLOAX_BIND_TOGGLE_AUTOCD=$(envvar_value FLOAX_BIND_TOGGLE_AUTOCD)
FLOAX_BIND_TOGGLE_TITLE=$(envvar_value FLOAX_BIND_TOGGLE_TITLE)

set_bindings() {
  tmux bind -n C-M-s run "$CURRENT_DIR/zoom-options.sh in"
  tmux bind -n c-M-b run "$CURRENT_DIR/zoom-options.sh out"
  tmux bind -n C-M-f run "$CURRENT_DIR/zoom-options.sh full"
  tmux bind -n C-M-r run "$CURRENT_DIR/zoom-options.sh reset"
  tmux bind -n C-M-e run "$CURRENT_DIR/embed.sh embed"
  tmux bind -n C-M-d run "$CURRENT_DIR/zoom-options.sh lock"
  tmux bind -n C-M-u run "$CURRENT_DIR/zoom-options.sh unlock"
  tmux bind -n "$FLOAX_BIND_SNAP_LEFT" run "$CURRENT_DIR/snap.sh left"
  tmux bind -n "$FLOAX_BIND_SNAP_DOWN" run "$CURRENT_DIR/snap.sh down"
  tmux bind -n "$FLOAX_BIND_SNAP_UP" run "$CURRENT_DIR/snap.sh up"
  tmux bind -n "$FLOAX_BIND_SNAP_RIGHT" run "$CURRENT_DIR/snap.sh right"
  tmux bind -n "$FLOAX_BIND_SNAP_CENTER" run "$CURRENT_DIR/snap.sh center"
  tmux bind -n "$FLOAX_BIND_TOGGLE_AUTOCD" run "$CURRENT_DIR/toggle-autocd.sh"
  tmux bind -n "$FLOAX_BIND_TOGGLE_TITLE"  run "$CURRENT_DIR/toggle-title.sh"
}

unset_bindings() {
  tmux unbind -n C-M-s
  tmux unbind -n C-M-b
  tmux unbind -n C-M-f
  tmux unbind -n C-M-r
  tmux unbind -n C-M-e
  tmux unbind -n C-M-d
  tmux unbind -n C-M-u
  tmux unbind -n "$FLOAX_BIND_SNAP_LEFT"
  tmux unbind -n "$FLOAX_BIND_SNAP_DOWN"
  tmux unbind -n "$FLOAX_BIND_SNAP_UP"
  tmux unbind -n "$FLOAX_BIND_SNAP_RIGHT"
  tmux unbind -n "$FLOAX_BIND_SNAP_CENTER"
  tmux unbind -n "$FLOAX_BIND_TOGGLE_AUTOCD"
  tmux unbind -n "$FLOAX_BIND_TOGGLE_TITLE"
}

tmux_version() {
  tmux -V | cut -d ' ' -f 2 | sed 's/[^0-9.]//g'
}

# Checks whether tmux version is >= 3.3
is_tmux_version_supported() {
  local version
  IFS='.' read -r -a version < <(tmux_version)

  if [ "${version[0]}" -gt 3 ]; then
    return 0
  fi

  # Minor version can be a number or alphanumeric, e.g. 3.3 vs 3.3a
  if [ "${version[0]}" -eq 3 ] && [ "${version[1]//[!0-9]/}" -ge 3 ]; then
    return 0
  fi

  return 1
}

compute_snap_geometry() {
  local direction=$1
  local origin_session real_w real_h half_w half_h right_x bottom_y
  origin_session=$(envvar_value ORIGIN_SESSION)
  real_w=""
  real_h=""
  if [ -n "$origin_session" ]; then
    real_w=$(tmux list-clients -t "$origin_session" -F '#{client_width}' 2>/dev/null | head -1)
    real_h=$(tmux list-clients -t "$origin_session" -F '#{client_height}' 2>/dev/null | head -1)
  fi
  if [ -z "$real_w" ] || [ -z "$real_h" ]; then
    real_w=$(tmux display -p '#{client_width}')
    real_h=$(tmux display -p '#{client_height}')
  fi
  half_w=$((real_w / 2))
  half_h=$((real_h / 2))
  right_x=$((real_w - half_w))
  bottom_y=$((real_h - 1))
  case "$direction" in
    left)   SNAP_PX=0;        SNAP_PY=$half_h;   SNAP_PW=$half_w;      SNAP_PH=$real_h ;;
    right)  SNAP_PX=$right_x; SNAP_PY=$half_h;   SNAP_PW=$half_w;      SNAP_PH=$real_h ;;
    up)     SNAP_PX=$half_w;  SNAP_PY=0;         SNAP_PW=$real_w;      SNAP_PH=$half_h ;;
    down)   SNAP_PX=$half_w;  SNAP_PY=$bottom_y; SNAP_PW=$real_w;      SNAP_PH=$half_h ;;
    center|"") SNAP_PX=C;     SNAP_PY=C;         SNAP_PW=$FLOAX_WIDTH; SNAP_PH=$FLOAX_HEIGHT ;;
    *) return 1 ;;
  esac
  return 0
}

tmux_popup() {
  if [ -z "$FLOAX_SESSION_NAME" ]; then
    FLOAX_SESSION_NAME="$DEFAULT_SESSION_NAME"
  fi
  # TODO: make this optional:
  current_dir=$(tmux display -p '#{pane_current_path}')
  scratch_path=$(tmux display -t "$FLOAX_SESSION_NAME" -p '#{pane_current_path}')
  scratch_cmd=$(tmux display -t "$FLOAX_SESSION_NAME" -p '#{pane_current_command}')

  # Only send `cd` if a known shell is in the foreground of the floax pane.
  # Otherwise send-keys would be swallowed by whatever TUI is running
  # (nvim, lazygit, htop, ...), which is almost never what the user wants.
  shells="${FLOAX_SHELL_COMMANDS:-zsh bash fish sh dash ksh}"
  is_shell=false
  for s in $shells; do
    if [ "$scratch_cmd" = "$s" ]; then
      is_shell=true
      break
    fi
  done

  if [ "$scratch_path" != "$current_dir" ] &&
    [ "$FLOAX_CHANGE_PATH" = "true" ] &&
    [ "$is_shell" = "true" ]; then
    tmux send-keys -R -t "$FLOAX_SESSION_NAME" " cd \"$current_dir\"" C-m
  fi

  if is_tmux_version_supported; then
    if ! pop; then
      tmux setenv -g FLOAX_WIDTH "$(tmux_option_or_fallback '@floax-width' '80%')"
      tmux setenv -g FLOAX_HEIGHT "$(tmux_option_or_fallback '@floax-height' '80%')"
      pop
    fi
  else
    tmux display-message \
      -d 2000 \
      "FloaX requires tmux version 3.3 or newer"
  fi
}

pop() {
  FLOAX_WIDTH=$(envvar_value FLOAX_WIDTH)
  FLOAX_HEIGHT=$(envvar_value FLOAX_HEIGHT)

  local title_visible
  title_visible=$(envvar_value FLOAX_TITLE_VISIBLE)
  if [ "$title_visible" = "false" ]; then
    FLOAX_TITLE=$(build_minimal_title)
  else
    FLOAX_TITLE=$(envvar_value FLOAX_TITLE)
    if [ -z "$FLOAX_TITLE" ]; then
      FLOAX_TITLE=$(build_default_title)
    fi
  fi

  FLOAX_SESSION_NAME=$(envvar_value FLOAX_SESSION_NAME)
  if [ -z "$FLOAX_SESSION_NAME" ]; then
    FLOAX_SESSION_NAME="$DEFAULT_SESSION_NAME"
  fi

  local snap_state
  snap_state=$(envvar_value FLOAX_SNAP_STATE)
  if ! compute_snap_geometry "$snap_state"; then
    compute_snap_geometry center
  fi

  tmux set-option -t "$FLOAX_SESSION_NAME" detach-on-destroy on
  tmux popup \
    -S fg="$FLOAX_BORDER_COLOR" \
    -s fg="$FLOAX_TEXT_COLOR" \
    -T "$FLOAX_TITLE" \
    -x "$SNAP_PX" -y "$SNAP_PY" \
    -w "$SNAP_PW" -h "$SNAP_PH" \
    -b rounded \
    -E \
    "tmux attach-session -t \"$FLOAX_SESSION_NAME\""
}
