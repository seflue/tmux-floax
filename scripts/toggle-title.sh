#!/usr/bin/env bash

CURRENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
source "$CURRENT_DIR/utils.sh"

current=$(envvar_value FLOAX_TITLE_VISIBLE)
if [ "$current" = "false" ]; then
  tmux setenv -g FLOAX_TITLE_VISIBLE "true"
else
  tmux setenv -g FLOAX_TITLE_VISIBLE "false"
fi

# Re-pop the popup so the new title takes effect; tmux popup -T is set
# at popup creation and cannot be changed on a live popup.
if [ "$(tmux display-message -p '#{session_name}')" = "$FLOAX_SESSION_NAME" ]; then
  tmux detach-client
fi
pop
