#!/usr/bin/env bash

CURRENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
source "$CURRENT_DIR/utils.sh"

direction=$1

# Read dimensions from the originating client. Inside the floax popup,
# `#{client_width}` would report the popup's size, not the terminal's.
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

# Coordinate notes (see tmux cmd-display-menu.c):
# -y is the bottom edge of the popup in top-down screen coords (y=0 = top
#    row); tmux subtracts h internally, so y=0 anchors the popup top, and
#    y=real_h-1 anchors its bottom.
# -x is the left edge. The `R` shortcut resolves to popup_pane_right, i.e.
#    the right edge of the calling pane, not the terminal, so we compute
#    the column ourselves.
case "$direction" in
    left)   px=0          ; py=$half_h    ; pw=$half_w       ; ph=$real_h       ;;
    right)  px=$right_x   ; py=$half_h    ; pw=$half_w       ; ph=$real_h       ;;
    up)     px=$half_w    ; py=0          ; pw=$real_w       ; ph=$half_h       ;;
    down)   px=$half_w    ; py=$bottom_y  ; pw=$real_w       ; ph=$half_h       ;;
    center) px=C          ; py=C          ; pw=$FLOAX_WIDTH  ; ph=$FLOAX_HEIGHT ;;
    *)
        tmux display-message "floax-snap: unknown direction '$direction'"
        exit 1
        ;;
esac

if [ -z "$FLOAX_TITLE" ]; then
    FLOAX_TITLE="$DEFAULT_TITLE"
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
    -x "$px" -y "$py" \
    -w "$pw" -h "$ph" \
    -b rounded \
    -E \
    "tmux attach-session -t \"$FLOAX_SESSION_NAME\""
