#!/usr/bin/env bash
# Builds DEFAULT_TITLE for the floax popup.
#
# Glyphs are stored as hex byte sequences (UTF-8) so this file stays pure
# ASCII. That keeps it safe to edit in any terminal/editor without
# Nerdfont rendering, and avoids accidental corruption when copying lines
# that contain private-use codepoints (which look like blanks).
#
# Each constant carries its codepoint and Nerdfont/unicode name.

# Powerline separator
TITLE_SEP=$(printf '\xee\x82\xbb')                 # U+E0BB pl-right_hard_divider

# Nerdfont icons (Material Design + FontAwesome)
TITLE_ICON_ZOOM_IN=$(printf  '\xf3\xb0\x98\x95')   # U+F0615 nf-md-magnify_plus
TITLE_ICON_ZOOM_OUT=$(printf '\xf3\xb0\x81\x8c')   # U+F004C nf-md-magnify_minus
TITLE_ICON_FULL=$(printf     '\xf3\xb0\x8a\x93')   # U+F0293 nf-md-fullscreen
TITLE_ICON_RESET=$(printf    '\xf3\xb0\x91\x93')   # U+F0453 nf-md-restore
TITLE_ICON_EMBED=$(printf    '\xf3\xb1\x82\xac')   # U+F10AC nf-md-pin
TITLE_ICON_LOCK=$(printf     '\xef\x80\xa3')       # U+F023  nf-fa-lock
TITLE_ICON_AUTOCD=$(printf   '\xf3\xb0\xbe\xb6')   # U+F0FB6 nf-md-folder_swap
TITLE_ICON_TOGGLE=$(printf   '\xf3\xb0\x88\x88')   # U+F0208 nf-md-eye

# Standard unicode (BMP, render in any unicode-capable font)
TITLE_ARROW_LEFT=$(printf  '\xe2\x86\x90')         # U+2190 LEFTWARDS ARROW
TITLE_ARROW_DOWN=$(printf  '\xe2\x86\x93')         # U+2193 DOWNWARDS ARROW
TITLE_ARROW_UP=$(printf    '\xe2\x86\x91')         # U+2191 UPWARDS ARROW
TITLE_ARROW_RIGHT=$(printf '\xe2\x86\x92')         # U+2192 RIGHTWARDS ARROW
TITLE_POS_CENTER=$(printf  '\xe2\x8c\x96')         # U+2316 POSITION INDICATOR

build_minimal_title() {
  printf 'C-M-t %s ' "$TITLE_ICON_TOGGLE"
}

build_default_title() {
  local s="$TITLE_SEP"
  local autocd_color autocd_label autocd_part
  if [ "$(envvar_value FLOAX_CHANGE_PATH)" = "true" ]; then
    autocd_color=green
    autocd_label=on
  else
    autocd_color=red
    autocd_label=off
  fi
  autocd_part=$(printf 'C-M-a #[fg=%s]%s %s#[default]' \
    "$autocd_color" "$TITLE_ICON_AUTOCD" "$autocd_label")

  printf 'FloaX: C-M-s %s  %s C-M-b %s  %s C-M-f %s  %s C-M-r %s  %s C-M-e %s  %s C-M-d %s  %s %s  %s C-M-t %s  %s C-M-h %s  %s C-M-j %s  %s C-M-k %s  %s C-M-l %s  %s C-M-c %s ' \
    "$TITLE_ICON_ZOOM_IN"  "$s" \
    "$TITLE_ICON_ZOOM_OUT" "$s" \
    "$TITLE_ICON_FULL"     "$s" \
    "$TITLE_ICON_RESET"    "$s" \
    "$TITLE_ICON_EMBED"    "$s" \
    "$TITLE_ICON_LOCK"     "$s" \
    "$autocd_part"         "$s" \
    "$TITLE_ICON_TOGGLE"   "$s" \
    "$TITLE_ARROW_LEFT"    "$s" \
    "$TITLE_ARROW_DOWN"    "$s" \
    "$TITLE_ARROW_UP"      "$s" \
    "$TITLE_ARROW_RIGHT"   "$s" \
    "$TITLE_POS_CENTER"
}
