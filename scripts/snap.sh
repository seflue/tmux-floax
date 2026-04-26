#!/usr/bin/env bash

CURRENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
source "$CURRENT_DIR/utils.sh"

direction=$1

# Coordinate notes (see tmux cmd-display-menu.c):
# -y is the bottom edge of the popup in top-down screen coords (y=0 = top
#    row); tmux subtracts h internally, so y=0 anchors the popup top, and
#    y=real_h-1 anchors its bottom.
# -x is the left edge. The `R` shortcut resolves to popup_pane_right, i.e.
#    the right edge of the calling pane, not the terminal, so we compute
#    the column ourselves.
if ! compute_snap_geometry "$direction"; then
    tmux display-message "floax-snap: unknown direction '$direction'"
    exit 1
fi

tmux setenv -g FLOAX_SNAP_STATE "$direction"

title_visible=$(envvar_value FLOAX_TITLE_VISIBLE)
if [ "$title_visible" = "false" ]; then
    FLOAX_TITLE=$(build_minimal_title)
elif [ -z "$FLOAX_TITLE" ]; then
    FLOAX_TITLE=$(build_default_title)
fi
if [ -z "$FLOAX_SESSION_NAME" ]; then
    FLOAX_SESSION_NAME="$DEFAULT_SESSION_NAME"
fi

if [ "$(tmux display-message -p '#{session_name}')" = "$FLOAX_SESSION_NAME" ]; then
    tmux detach-client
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
