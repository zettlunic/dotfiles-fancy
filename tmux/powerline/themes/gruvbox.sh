# shellcheck shell=bash disable=SC2034
# Gruvbox theme for tmux-powerline.
# Palette: Gruvbox Dark — pairs with starship's gruvbox-rainbow preset.

if tp_patched_font_in_use; then
	TMUX_POWERLINE_SEPARATOR_LEFT_BOLD=""
	TMUX_POWERLINE_SEPARATOR_LEFT_THIN=""
	TMUX_POWERLINE_SEPARATOR_RIGHT_BOLD=""
	TMUX_POWERLINE_SEPARATOR_RIGHT_THIN=""
else
	TMUX_POWERLINE_SEPARATOR_LEFT_BOLD="◀"
	TMUX_POWERLINE_SEPARATOR_LEFT_THIN="❮"
	TMUX_POWERLINE_SEPARATOR_RIGHT_BOLD="▶"
	TMUX_POWERLINE_SEPARATOR_RIGHT_THIN="❯"
fi

# Gruvbox Dark palette (hex)
gv_bg0_h="#1d2021"
gv_bg0="#282828"
gv_bg1="#3c3836"
gv_bg2="#504945"
gv_bg4="#7c6f64"
gv_fg0="#fbf1c7"
gv_fg1="#ebdbb2"
gv_red="#fb4934"
gv_green="#b8bb26"
gv_yellow="#fabd2f"
gv_blue="#83a598"
gv_purple="#d3869b"
gv_aqua="#8ec07c"
gv_orange="#fe8019"
gv_gray="#a89984"

TMUX_POWERLINE_DEFAULT_BACKGROUND_COLOR=${TMUX_POWERLINE_DEFAULT_BACKGROUND_COLOR:-$gv_bg0}
TMUX_POWERLINE_DEFAULT_FOREGROUND_COLOR=${TMUX_POWERLINE_DEFAULT_FOREGROUND_COLOR:-$gv_fg1}
TMUX_POWERLINE_SEG_AIR_COLOR=$(tp_air_color)

TMUX_POWERLINE_DEFAULT_LEFTSIDE_SEPARATOR=${TMUX_POWERLINE_DEFAULT_LEFTSIDE_SEPARATOR:-$TMUX_POWERLINE_SEPARATOR_RIGHT_BOLD}
TMUX_POWERLINE_DEFAULT_RIGHTSIDE_SEPARATOR=${TMUX_POWERLINE_DEFAULT_RIGHTSIDE_SEPARATOR:-$TMUX_POWERLINE_SEPARATOR_LEFT_BOLD}

# Window status: current = inverse pill with index + name.
if [ -z "$TMUX_POWERLINE_WINDOW_STATUS_CURRENT" ]; then
	TMUX_POWERLINE_WINDOW_STATUS_CURRENT=(
		"#[$(tp_format inverse)]"
		"$TMUX_POWERLINE_DEFAULT_LEFTSIDE_SEPARATOR"
		" #I#F "
		"$TMUX_POWERLINE_SEPARATOR_RIGHT_THIN"
		" #W "
		"#[$(tp_format regular)]"
		"$TMUX_POWERLINE_DEFAULT_LEFTSIDE_SEPARATOR"
	)
fi

if [ -z "$TMUX_POWERLINE_WINDOW_STATUS_STYLE" ]; then
	TMUX_POWERLINE_WINDOW_STATUS_STYLE=("$(tp_format regular)")
fi

if [ -z "$TMUX_POWERLINE_WINDOW_STATUS_FORMAT" ]; then
	TMUX_POWERLINE_WINDOW_STATUS_FORMAT=(
		"#[$(tp_format regular)]"
		"  #I#{?window_flags,#F, } "
		"$TMUX_POWERLINE_SEPARATOR_RIGHT_THIN"
		" #W "
	)
fi

# Segment format: "<name> <bg> <fg> [extra]"

# Left side: session info, host, IPs, vcs branch.
if [ -z "$TMUX_POWERLINE_LEFT_STATUS_SEGMENTS" ]; then
	TMUX_POWERLINE_LEFT_STATUS_SEGMENTS=(
		"tmux_session_info $gv_orange $gv_bg0_h"
		"hostname $gv_yellow $gv_bg0_h"
		"lan_ip $gv_green $gv_bg0_h ${TMUX_POWERLINE_SEPARATOR_RIGHT_THIN}"
		"wan_ip $gv_green $gv_bg0_h"
		"vcs_branch $gv_blue $gv_bg0_h"
	)
fi

# Right side: pwd, load, battery, weather, date/time.
if [ -z "$TMUX_POWERLINE_RIGHT_STATUS_SEGMENTS" ]; then
	TMUX_POWERLINE_RIGHT_STATUS_SEGMENTS=(
		"pwd $gv_purple $gv_bg0_h"
		"load $gv_bg2 $gv_fg1"
		"battery $gv_yellow $gv_bg0_h"
		"weather $gv_orange $gv_bg0_h"
		"date_day $gv_gray $gv_bg0_h"
		"date $gv_gray $gv_bg0_h ${TMUX_POWERLINE_SEPARATOR_LEFT_THIN}"
		"time $gv_gray $gv_bg0_h ${TMUX_POWERLINE_SEPARATOR_LEFT_THIN}"
	)
fi
