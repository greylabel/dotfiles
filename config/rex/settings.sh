#!/usr/bin/env bash
# Apply the Ghostty look and behavior to Rex.app's settings.
#
# Rex keeps these settings in the app (macOS defaults), not in init.lua, so
# this script sets them through Rex's remote control actions. Run it after
# changing config/ghostty/config.ghostty, as with iterm2/generate.py. It is
# safe to run again: a theme is imported only if Rex doesn't have it yet.
#
# Needs Rex.app running with Settings > General > Remote Control on.

set -euo pipefail

ghostty_config="$(cd "$(dirname "${BASH_SOURCE[0]}")/../ghostty" && pwd)/config.ghostty"
ghostty_themes=/Applications/Ghostty.app/Contents/Resources/ghostty/themes

# Values of a Ghostty key, one per line, without surrounding quotes
ghostty() {
  sed -nE "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*\"?([^\"]*)\"?[[:space:]]*$/\1/p" "$ghostty_config"
}

# The client ID of the running Rex.app (it changes each time the app starts)
app=$(rex client ls --json | python3 -I -c '
import json, sys
for c in json.load(sys.stdin)["clients"]:
    if c.get("info", {}).get("kind") == "app":
        print(c["client_id"])
        break
')
if [ -z "$app" ]; then
  echo "Rex.app is not running." >&2
  exit 1
fi

set_() { rex -C "$app" "do" "client.setting.$1" "value=$2" >/dev/null; }

# Theme: theme = dark:<name>,light:<name>
theme=$(ghostty theme)
IFS=, read -r -a parts <<<"$theme"
for part in "${parts[@]}"; do
  mode=${part%%:*}
  name=${part#*:}
  if ! set_ "themes.$mode.palette" "$name" 2>/dev/null; then
    rex -C "$app" "do" client.theme.import path="$ghostty_themes/$name" >/dev/null
    set_ "themes.$mode.palette" "$name"
  fi
done
set_ interface.appearance.scheme auto

# Tabs down the left side, as in iTerm2
set_ interface.toolbar.layout left

# Fonts: the first font-family is the font, the rest are fallbacks in order
fonts=()
while IFS= read -r font; do fonts+=("$font"); done < <(ghostty font-family)
set_ terminal.typography.font "${fonts[0]}"
fallbacks=$(printf '%s, ' "${fonts[@]:1}")
set_ terminal.advanced_fonts.fallback_fonts "${fallbacks%, }"
set_ terminal.typography.size "$(ghostty font-size)"

# adjust-cell-height = 25% is Rex's line height 25 (extra height in percent)
cell_height=$(ghostty adjust-cell-height)
set_ terminal.typography.line_height "${cell_height%\%}"

# The rest match the Ghostty config by hand:
# font-feature = -calt/-liga/-clig
set_ terminal.advanced_fonts.ligatures false
# bold-is-bright = true
set_ terminal.colors.bold_bright always
# Ghosthub's minimum-contrast = 1: don't shift the theme's colors
set_ terminal.colors.contrast false
# cursor-style = block, cursor-style-blink = false
set_ terminal.cursor.style block
set_ terminal.cursor.blink off
# macos-option-as-alt = left
set_ terminal.keyboard.option left_sends_alt
# copy-on-select = false
set_ terminal.selection.copy_on_select false

echo "Rex.app settings now match $ghostty_config."
