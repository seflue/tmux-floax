#!/usr/bin/env bash

CURRENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
source "$CURRENT_DIR/utils.sh"

current=$(envvar_value FLOAX_CHANGE_PATH)
if [ "$current" = "true" ]; then
  tmux setenv -g FLOAX_CHANGE_PATH "false"
  tmux display-message "floax: auto-cd off"
else
  tmux setenv -g FLOAX_CHANGE_PATH "true"
  tmux display-message "floax: auto-cd on"
fi
