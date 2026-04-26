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

# Re-pop the popup so the title reflects the new state immediately;
# tmux popup -T is set at popup creation and cannot be updated live.
if [ "$(tmux display-message -p '#{session_name}')" = "$FLOAX_SESSION_NAME" ]; then
  tmux detach-client
fi
pop
