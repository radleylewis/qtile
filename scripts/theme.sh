#!/bin/sh
# Switch the desktop colour theme: theme.sh [electric|melange] (no argument: toggle).
# The qtile bar, rofi, mako and the wallpaper follow; terminal tools (alacritty, tmux,
# nvim) stay melange, and swaylock keeps its own colours.
# The choice is kept in ~/.config/qtile/theme (gitignored), as are the links it sets.
# --startup: apply the saved theme without reloading anything (used by autostart.sh).
set -eu

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
QTILE="$CONFIG/qtile"
STATE="$QTILE/theme"
current=$(cat "$STATE" 2>/dev/null || echo melange)

startup=0
case "${1:-}" in
--startup) startup=1 theme=$current ;;
electric | melange) theme=$1 ;;
"") if [ "$current" = melange ]; then theme=electric; else theme=melange; fi ;;
*)
	echo "usage: $0 [electric|melange|--startup]" >&2
	exit 1
	;;
esac
case "$theme" in electric | melange) ;; *) theme=melange ;; esac

echo "$theme" >"$STATE"
ln -sfn "palettes/$theme.rasi" "$CONFIG/rofi/palette.rasi"
ln -sfn "themes/$theme" "$CONFIG/mako/theme"

pkill -x swaybg || true
setsid -f swaybg -m fill -i "$QTILE/assets/wallpapers/$theme.jpg" >/dev/null 2>&1

if [ "$startup" -eq 0 ]; then
	makoctl reload
	qtile cmd-obj -o cmd -f reload_config
fi
