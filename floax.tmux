#!/usr/bin/env bash

CURRENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
source "$CURRENT_DIR/scripts/utils.sh"

tmux bind-key $(tmux_option_or_fallback "@floax-bind" "p") run-shell "$CURRENT_DIR/floax.sh"
tmux bind-key "$(tmux_option_or_fallback "@floax-bind-menu" "P")" run-shell "$CURRENT_DIR/menu.sh"

tmux setenv -g FLOAX_WIDTH "$(tmux_option_or_fallback '@floax-width' '80%')" 
tmux setenv -g FLOAX_HEIGHT "$(tmux_option_or_fallback '@floax-height' '80%')" 

# Options: black, red, green, yellow, blue, magenta, cyan, white
tmux setenv -g FLOAX_BORDER_COLOR "$(tmux_option_or_fallback '@floax-border-color' 'magenta')" 
tmux setenv -g FLOAX_TEXT_COLOR "$(tmux_option_or_fallback '@floax-text-color' 'blue')" 
user_title="$(tmux show-option -gqv '@floax-title')"
if [ -n "$user_title" ]; then
  tmux setenv -g FLOAX_TITLE "$user_title"
else
  tmux setenv -g FLOAX_TITLE ""
fi
tmux setenv -g FLOAX_CHANGE_PATH "$(tmux_option_or_fallback '@floax-change-path' 'true')"
tmux setenv -g FLOAX_SHELL_COMMANDS "$(tmux_option_or_fallback '@floax-shell-commands' 'zsh bash fish sh dash ksh')"
tmux setenv -g FLOAX_SESSION_NAME "$(tmux_option_or_fallback '@floax-session-name' "${DEFAULT_SESSION_NAME}")"

tmux setenv -g FLOAX_BIND_SNAP_LEFT   "$(tmux_option_or_fallback '@floax-bind-snap-left'   'C-M-h')"
tmux setenv -g FLOAX_BIND_SNAP_DOWN   "$(tmux_option_or_fallback '@floax-bind-snap-down'   'C-M-j')"
tmux setenv -g FLOAX_BIND_SNAP_UP     "$(tmux_option_or_fallback '@floax-bind-snap-up'     'C-M-k')"
tmux setenv -g FLOAX_BIND_SNAP_RIGHT  "$(tmux_option_or_fallback '@floax-bind-snap-right'  'C-M-l')"
tmux setenv -g FLOAX_BIND_SNAP_CENTER "$(tmux_option_or_fallback '@floax-bind-snap-center' 'C-M-c')"

tmux setenv -g FLOAX_BIND_TOGGLE_AUTOCD "$(tmux_option_or_fallback '@floax-bind-toggle-autocd' 'C-M-a')"
tmux setenv -g FLOAX_BIND_TOGGLE_TITLE  "$(tmux_option_or_fallback '@floax-bind-toggle-title'  'C-M-t')"

tmux setenv -g FLOAX_TITLE_VISIBLE "$(tmux_option_or_fallback '@floax-title-visible' 'false')"
tmux setenv -g FLOAX_TITLE_ASCII   "$(tmux_option_or_fallback '@floax-title-ascii'   'false')"

eval "$(tmux showenv -s)"
