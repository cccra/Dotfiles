#!/bin/sh
# Desktop palette: the colours, radius, border and font every themed app uses,
# in a dark and a light set. The `theme` command applies one of them.
#
#   . ~/.config/theme/palette.sh       load the current set as shell variables
#   palette.sh                         print swatches in the terminal
#   palette.sh <app>                   print that app's colours (the list is at the end)
#   THEME=light palette.sh ...         use that set
#
# Two text colours have separate roles: `fg` is text inside content (terminal,
# PDFs, notifications, launcher), `chrome` is the quieter text and borders of the
# desktop chrome (bar, popups, focused-window border).
#
# Amber has two as well: `accent` is amber text, icons and lines, which has to
# stand out from the background, with `on_accent` for anything on top of it; `fill`
# is a bright amber area with `ink` on top.

dark() {
	theme=dark
	# ── Terminal (ANSI 0–15) ──
	color0="#131111"   # black
	color1="#ea6962"   # red
	color2="#7cd87c"   # green
	color3="#ffb64d"   # yellow / amber
	color4="#7daea3"   # blue
	color5="#d3869b"   # magenta
	color6="#89b482"   # cyan
	color7="#d5eae4"   # white
	color8="#7c6f64"   # bright black
	color9="#f28534"   # bright red
	color10="#aee486"  # bright green
	color11="#ffb64d"  # bright yellow
	color12="#90c3d5"  # bright blue
	color13="#e65aba"  # bright magenta
	color14="#97dcd3"  # bright cyan
	color15="#e4f0e7"  # bright white
	# ── Base ──
	bg="#131111"
	fg="#fbf1c7"
	cursor="#fbf1c7"
	cursor_text="#555555"
	# ── Desktop chrome (bar, panels, Hyprland borders) ──
	surface="#1d1a19"
	surface_hi="#2b2624"
	surface_top="#3d3633"
	window="$bg"            # GTK and Qt windows: headers, toolbars
	view="$surface"         # GTK and Qt content: file lists, text, cards
	chrome="#ccba9a"
	dim="#7a6f5c"
	accent="#ffb64d"
	on_accent="#131111"
	accent_soft="#4d453c"   # behind amber glyphs, and lit workspaces
	second="#90c3d5"
	red="#e78284"
	on_red="#131111"
	green="#a6d189"
	border="#ccba9a"        # focused window
	border_idle="#484848"   # other windows
	window_border="#484848" # panels
	bg_alpha="0.7"          # bar chips and translucent surfaces: $bg at this opacity
	# ── Websites (Dark Reader) ──
	# Grey text on a page takes the hue and saturation of web_fg, so it is a muted
	# cream: a saturated one turns greys yellow.
	web_bg="$bg"
	web_fg="#d5c7b0"
	web_link="#c99a5b"      # softer than $accent, which glares at the size of a heading
	web_visited="#a97b86"
	code_fg="$web_fg"       # Neovim
	# ── Window opacity ──
	active_opacity=0.93
	inactive_opacity=0.8
}

# The terminal colours run from light (black) to dark (white), so that programs
# which use "white" for text stay readable.
light() {
	theme=light
	# ── Terminal (ANSI 0–15) ──
	color0="#faf1dc"
	color1="#b03a3c"
	color2="#4b7324"
	color3="#9a5700"
	color4="#33707a"
	color5="#96456a"
	color6="#3f7655"
	color7="#69503f"
	color8="#846753"
	color9="#b84c12"
	color10="#4f7d1f"
	color11="#9a5700"
	color12="#2d6b82"
	color13="#b02f86"
	color14="#1f7a72"
	color15="#513f34"
	# ── Base ──
	bg="#faf1dc"
	fg="#513f34"
	cursor="#513f34"
	cursor_text="#faf1dc"
	# ── Desktop chrome ──
	surface="#f2e6cb"
	surface_hi="#e8d8b7"
	surface_top="#dbc9a4"
	window="$surface"
	view="$bg"
	chrome="#69503f"
	dim="#816450"
	accent="#9a5700"
	on_accent="#faf1dc"
	accent_soft="#f4deae"
	second="#2d6b82"
	red="#b03a3c"
	on_red="#faf1dc"
	green="#4b7324"
	border="#826849"
	border_idle="$surface_top"
	window_border="#c5b18b"
	bg_alpha="0.8"
	# ── Websites (Dark Reader) ──
	web_bg="$bg"
	web_fg="#30261f"   # darker than $fg: Dark Reader lightens the text of most pages
	web_link="$accent"
	web_visited="$color5"
	code_fg="$fg"           # Neovim
	# ── Window opacity ──
	active_opacity=0.97
	inactive_opacity=0.92
}

# ── Shared by both ──────────────────────────────────────────────────
fill="#ffb64d"
ink="#131111"
radius=8           # windows, notifications, launcher
border_width=2
font="JetBrainsMono Nerd Font"

case "${THEME:-$(cat "$HOME/.local/state/theme/name" 2>/dev/null)}" in
	light) light ;;
	*) dark ;;
esac

# Everything below runs only when the file is executed, not sourced.
# `return` succeeds only in a sourced file (bash and zsh alike).
(return 0 2>/dev/null) && return 0

swatch() { # name hex
	r=$(printf '%d' "0x$(echo "$2" | cut -c2-3)")
	g=$(printf '%d' "0x$(echo "$2" | cut -c4-5)")
	b=$(printf '%d' "0x$(echo "$2" | cut -c6-7)")
	printf '\033[48;2;%s;%s;%sm      \033[0m %-14s %s\n' "$r" "$g" "$b" "$1" "$2"
}

# Names that libadwaita and adw-gtk3 share.
adwaita() { # format, with %s for name and colour
	while read -r name value; do
		# shellcheck disable=SC2059
		[ -n "$name" ] && printf "$1" "$name" "$value"
	done <<-END
		accent_color $accent
		accent_bg_color $fill
		accent_fg_color $ink
		destructive_color $red
		destructive_bg_color $red
		destructive_fg_color $on_red
		error_color $red
		error_bg_color $red
		error_fg_color $on_red
		success_color $green
		success_bg_color $green
		success_fg_color $bg
		warning_color $accent
		warning_bg_color $fill
		warning_fg_color $ink
		window_bg_color $window
		window_fg_color $fg
		view_bg_color $view
		view_fg_color $fg
		headerbar_bg_color $window
		headerbar_fg_color $chrome
		headerbar_border_color $chrome
		headerbar_backdrop_color $window
		sidebar_bg_color $surface
		sidebar_fg_color $chrome
		sidebar_backdrop_color $surface
		sidebar_border_color $surface_hi
		secondary_sidebar_bg_color $surface
		secondary_sidebar_fg_color $chrome
		secondary_sidebar_backdrop_color $surface
		card_bg_color $view
		card_fg_color $fg
		dialog_bg_color $surface
		dialog_fg_color $fg
		popover_bg_color $surface_hi
		popover_fg_color $fg
		thumbnail_bg_color $surface_hi
		thumbnail_fg_color $fg
	END
}

case "${1:-}" in
kitty)
	echo "foreground  $fg"
	echo "background  $bg"
	echo "cursor      $cursor"
	echo "cursor_text_color $cursor_text"
	echo "selection_foreground $ink"
	echo "selection_background $fill"
	i=0
	while [ $i -le 15 ]; do
		eval "echo \"color$i \$color$i\""
		i=$((i + 1))
	done
	;;
fuzzel)
	# fuzzel takes RRGGBBAA without '#'.
	hx() { printf '%s%s' "$(echo "$1" | cut -c2-)" "$2"; }
	[ "$theme" = light ] && back=e0 || back=bf
	echo "[colors]"
	echo "background=$(hx "$bg" $back)"
	echo "text=$(hx "$fg" ff)"
	echo "prompt=$(hx "$accent" ff)"
	echo "placeholder=$(hx "$dim" ff)"
	echo "input=$(hx "$fg" ff)"
	echo "match=$(hx "$accent" ff)"
	echo "selection=$(hx "$surface_hi" ff)"
	echo "selection-text=$(hx "$fg" ff)"
	echo "selection-match=$(hx "$accent" ff)"
	echo "counter=$(hx "$dim" ff)"
	echo "border=$(hx "$border" bb)"
	;;
qt6ct)
	# One colour per QPalette role, in qt6ct's order: WindowText, Button,
	# Light, Midlight, Dark, Mid, Text, BrightText, ButtonText, Base, Window,
	# Shadow, Highlight, HighlightedText, Link, LinkVisited, AlternateBase,
	# NoRole, ToolTipBase, ToolTipText, PlaceholderText.
	# Light/Midlight/Dark/Mid are the bevel shades Fusion draws around buttons.
	row() { printf '#ff%s' "$(echo "$1" | cut -c2-)"; shift; for c; do printf ', #ff%s' "$(echo "$c" | cut -c2-)"; done; echo; }
	if [ "$theme" = light ]; then
		bevel="#fffbf0 #f6ebd3 $window_border $surface_top" shadow="#948263"
	else
		bevel="$surface_top #332d2a #0c0a0a $surface" shadow="#000000"
	fi
	text=$fg
	set_roles() {
		roles="$text $surface_hi $bevel $text $fg $text $view $window $shadow $fill $ink $color12 $color5 $window $bg $surface_hi $fg $dim"
	}
	echo "[ColorScheme]"
	set_roles; printf 'active_colors=';   row $roles
	printf 'inactive_colors='; row $roles
	text=$dim; set_roles; printf 'disabled_colors='; row $roles
	;;
gtk3)
	# A theme of its own on top of adw-gtk3, whose widgets take named colours.
	[ "$theme" = light ] && base=adw-gtk3 || base=adw-gtk3-dark
	echo "@import url(\"/usr/share/themes/$base/gtk-3.0/gtk.css\");"
	adwaita '@define-color %s %s;\n'
	# Caja's side pane is a list, which takes the content colour by default.
	echo ".caja-side-pane .view:not(:selected) { background-color: @sidebar_bg_color; }"
	# Smaller controls, for a screen of 1280x720 points.
	cat <<-END
		button { min-height: 18px; padding: 3px 8px; }
		entry, spinbutton:not(.vertical) { min-height: 24px; }
		headerbar { min-height: 34px; }
		menubar > menuitem { min-height: 14px; padding: 3px 7px; }
		menu menuitem, .menu menuitem { min-height: 14px; padding: 4px 8px; }
		notebook > header > tabs > tab { min-height: 22px; padding: 2px 10px; }
	END
	;;
gtk4)
	# Both sets: GTK picks by the desktop's colour scheme, also while running.
	for set in light dark; do
		$set
		echo "@media (prefers-color-scheme: $set) {"
		echo "  :root {"
		adwaita '%s %s;\n' | awk '{ gsub("_", "-", $1); print "    --" $1 ": " $2 }'
		echo "  }"
		echo "}"
	done
	;;
waybar)
	echo "@define-color bg      alpha($bg, $bg_alpha);"
	echo "@define-color solid   $bg;"
	echo "@define-color fg      $chrome;"
	echo "@define-color accent  $accent;"
	echo "@define-color tile    $accent_soft;"
	echo "@define-color dim     $dim;"
	echo "@define-color red     $red;"
	echo "@define-color on_red  $on_red;"
	echo "@define-color green   $green;"
	;;
dunst)
	cat <<-END
		[global]
		    frame_color = "${fill}cc"
		[urgency_low]
		    background = "${bg}$([ "$theme" = light ] && echo dd || echo 55)"
		    foreground = "$fg"
		[urgency_normal]
		    background = "${bg}$([ "$theme" = light ] && echo dd || echo 44)"
		    foreground = "$fg"
		[urgency_critical]
		    background = "${red}66"
		    foreground = "$fg"
		    frame_color = "$fill"
	END
	;;
zathura)
	cat <<-END
		set recolor-lightcolor "$bg"
		set recolor-darkcolor "$fg"
		set default-bg "$bg"
		set default-fg "$fg"
		set highlight-color "$fill"
		set highlight-active-color "#ee5634"
		set statusbar-bg "$surface"
		set statusbar-fg "$chrome"
		set inputbar-bg "$surface"
		set inputbar-fg "$fg"
		set notification-bg "$surface"
		set notification-fg "$fg"
		set index-bg "$bg"
		set index-fg "$fg"
		set index-active-bg "$fill"
		set index-active-fg "$ink"
	END
	;;
hyprland)
	hx() { echo "$1" | cut -c2-; }
	cat <<-END
		return {
		  active_border    = "rgba($(hx "$border")ff)",
		  inactive_border  = "rgba($(hx "$border_idle")ff)",
		  active_opacity   = $active_opacity,
		  inactive_opacity = $inactive_opacity,
		}
	END
	;;
hyprlock)
	# Variables for hyprlock.conf. The lock screen is dark in both.
	dark
	hx() { echo "$1" | cut -c2-; }
	cat <<-END
		\$scrim = rgba($(hx "$bg")b3)
		\$surface = rgb($(hx "$surface"))
		\$chrome = rgb($(hx "$chrome"))
		\$accent = rgb($(hx "$accent"))
		\$second = rgb($(hx "$second"))
		\$red = rgb($(hx "$red"))
		\$window_border = rgb($(hx "$window_border"))
		\$border_width = $border_width
		\$font = $font
	END
	;;
quickshell)
	cat <<-END
		{
		  "name": "$theme",
		  "bg": "$bg",
		  "bgAlpha": $bg_alpha,
		  "surface": "$surface",
		  "surfaceHi": "$surface_hi",
		  "fg": "$chrome",
		  "dim": "$dim",
		  "accent": "$accent",
		  "accentSoft": "$accent_soft",
		  "fill": "$fill",
		  "ink": "$ink",
		  "second": "$second",
		  "red": "$red",
		  "overRed": "$on_red",
		  "green": "$green",
		  "hues": ["$red", "$color5", "$accent", "$second", "$color14", "$green", "$color9"],
		  "windowBorder": "$window_border"
		}
	END
	;;
spicetify)
	# color.ini. spicetify makes each one a --spice-* variable. `header` is the
	# title in a panel's border; `over-media` is text on artwork.
	hx() { echo "$1" | cut -c2-; }
	[ "$theme" = light ] && over_media=$bg || over_media=$fg
	echo "[palette]"
	while read -r name value; do
		echo "$name = $(hx "$value")"
	done <<-END
		main $bg
		text $fg
		subtext $chrome
		accent $accent
		accent-active $accent
		accent-inactive $bg
		banner $accent
		border-active $accent
		border-inactive $window_border
		header $dim
		highlight $surface_top
		notification $second
		notification-error $red
		misc $dim
		over-media $over_media
	END
	;;
zen)
	# userChrome.css. Both sets: each colour is light-dark(light, dark), and Zen
	# picks by the desktop's colour scheme. !important here outranks the inline
	# colours Zen sets for the current space.
	light; for v in bg surface surface_hi surface_top fg chrome dim accent on_accent accent_soft red window_border; do eval "l_$v=\$$v"; done
	dark
	ld() { eval "printf 'light-dark(%s, %s)' \"\$l_$1\" \"\$$1\""; }
	cat <<-END
		:root {
		  --zen-primary-color: $(ld accent) !important;
		  --toolbox-textcolor: $(ld chrome) !important;
		  --toolbar-color: $(ld chrome) !important;
		  --lwt-text-color: $(ld chrome) !important;
		  --zen-colors-primary: $(ld surface_hi) !important;
		  --zen-colors-secondary: $(ld surface_hi) !important;
		  --zen-colors-tertiary: $(ld surface) !important;
		  --zen-colors-hover-bg: $(ld surface_hi) !important;
		  --zen-colors-input-bg: $(ld surface) !important;
		  --zen-colors-primary-foreground: $(ld fg) !important;
		  --zen-colors-border: $(ld surface_top) !important;
		  --zen-colors-border-contrast: $(ld window_border) !important;
		  --zen-dialog-background: $(ld surface) !important;
		  --zen-urlbar-background: $(ld surface) !important;
		  --zen-urlbar-background-base: $(ld surface) !important;
		  --zen-urlbar-background-transparent: $(ld surface) !important;
		  --zen-browser-content-background: $(ld bg) !important;
		  --zen-compact-mode-toolbar-background: $(ld bg) !important;
		  --zen-toolbar-element-bg: $(ld surface_hi) !important;
		  --zen-toolbar-element-bg-hover: $(ld surface_top) !important;
		  --zen-themed-toolbar-bg-transparent: $(ld bg) !important;
		  --toolbar-bgcolor: $(ld bg) !important;
		  --toolbar-field-background-color: $(ld surface) !important;
		  --toolbar-field-focus-background-color: $(ld surface) !important;
		  --toolbar-field-color: $(ld fg) !important;
		  --toolbar-field-focus-color: $(ld fg) !important;
		  --arrowpanel-background: $(ld surface) !important;
		  --arrowpanel-color: $(ld fg) !important;
		  --arrowpanel-border-color: $(ld window_border) !important;
		  --tab-selected-bgcolor: $(ld surface_hi) !important;
		  --tab-selected-textcolor: $(ld fg) !important;
		  --urlbarView-highlight-background: $(ld surface_hi) !important;
		  --urlbarView-highlight-color: $(ld fg) !important;
		  --color-accent-primary: $(ld accent) !important;
		  --color-accent-primary-hover: $(ld accent) !important;
		  --color-accent-primary-active: $(ld accent) !important;
		  --button-text-color-primary: $(ld on_accent) !important;
		  --focus-outline-color: $(ld accent) !important;
		}

		/* The window and sidebar, which carry the current space's gradient. */
		:root,
		#zen-browser-background,
		#zen-toolbar-background,
		zen-workspace {
		  --zen-main-browser-background: $(ld bg) !important;
		  --zen-main-browser-background-toolbar: $(ld bg) !important;
		  --zen-main-browser-background-old: $(ld bg) !important;
		  --zen-main-browser-background-toolbar-old: $(ld bg) !important;
		  --toolbox-textcolor: $(ld chrome) !important;
		}
		:root,
		#tabbrowser-tabs,
		#tabbrowser-tabs * {
		  --tab-background-color-selected: $(ld surface_hi) !important;
		}
	END
	;;
zen-content)
	# userContent.css: Zen's own pages (settings, new tab, add-ons), and websites.
	light; for v in bg surface surface_hi fg dim accent on_accent window_border; do eval "l_$v=\$$v"; done
	dark
	ld() { eval "printf 'light-dark(%s, %s)' \"\$l_$1\" \"\$$1\""; }
	cat <<-END
		@-moz-document url-prefix("about:"), url-prefix("chrome:") {
		  :root {
		    --background-color-canvas: $(ld bg) !important;
		    --background-color-box: $(ld surface) !important;
		    --in-content-page-background: $(ld bg) !important;
		    --in-content-page-color: $(ld fg) !important;
		    --in-content-box-background: $(ld surface) !important;
		    --in-content-box-info-background: $(ld surface) !important;
		    --in-content-deemphasized-text: $(ld dim) !important;
		    --in-content-border-color: $(ld window_border) !important;
		    --in-content-primary-button-background: $(ld accent) !important;
		    --in-content-primary-button-text-color: $(ld on_accent) !important;
		    --newtab-background-color: $(ld bg) !important;
		    --newtab-background-color-secondary: $(ld surface) !important;
		    --newtab-text-primary-color: $(ld fg) !important;
		    --color-accent-primary: $(ld accent) !important;
		    --color-accent-primary-hover: $(ld accent) !important;
		    --color-accent-primary-active: $(ld accent) !important;
		    --button-text-color-primary: $(ld on_accent) !important;
		    --link-color: $(ld accent) !important;
		    --text-color: $(ld fg) !important;
		    --zen-primary-color: $(ld accent) !important;
		    --zen-colors-tertiary: $(ld surface) !important;
		  }
		}
	END
	# DuckDuckGo's links and switches. Dark Reader reads its own copy of each of a
	# page's variables, named after what it colours.
	for set in light dark; do
		$set
		echo "@-moz-document domain(\"duckduckgo.com\") {"
		echo "  @media (prefers-color-scheme: $set) {"
		echo "    :root, body {"
		while read -r kind name value; do
			echo "      --$name: $value !important;"
			echo "      --darkreader-$kind--$name: $value !important;"
		done <<-END
			text theme-col-txt-title $web_link
			text theme-col-txt-title-visited $web_visited
			text sds-color-text-link-01 $web_link
			text sds-color-text-link-01-visited $web_visited
			text ds-link-primary $web_link
			text ds-link-primary-visited $web_visited
			text ds-link-header $web_link
			bg ds-link-header $web_link
			text ds-accent-primary-text-color $web_link
			bg ds-accent-primary $web_link
			border ds-accent-primary $web_link
			text ds-accent-primary-content-color $bg
		END
		echo "    }"
		echo "  }"
		echo "}"
	done
	;;
nvim)
	# Read by lua/themes/desktop.lua in the Neovim config.
	cat <<-END
		return {
		  type = "$theme",
		  bg = "$bg",
		  fg = "$code_fg",
		  surface = "$surface",
		  surface_hi = "$surface_hi",
		  surface_top = "$surface_top",
		  chrome = "$chrome",
		  dim = "$dim",
		  accent = "$accent",
		  second = "$second",
		  red = "$red",
		  green = "$green",
		  keyword = "$color1",
		  blue = "$color4",
		  magenta = "$color5",
		  aqua = "$color6",
		  orange = "$color9",
		  teal = "$color14",
		}
	END
	;;
dark-reader)
	# Settings to import in the Dark Reader extension. Both sets: it picks by the
	# desktop's colour scheme. Brightness, contrast and sepia are neutral, so that
	# a white page gets exactly $web_bg. An import replaces every key of "theme" and
	# leaves the settings that are not in the file, such as the site lists.
	light; l_bg=$web_bg l_fg=$web_fg
	dark
	cat <<-END
		{
		  "schemeVersion": 2,
		  "enabled": true,
		  "automation": { "enabled": true, "mode": "system", "behavior": "Scheme" },
		  "theme": {
		    "mode": 1,
		    "brightness": 100,
		    "contrast": 100,
		    "grayscale": 0,
		    "sepia": 0,
		    "useFont": false,
		    "fontFamily": "Open Sans",
		    "textStroke": 0,
		    "engine": "dynamicTheme",
		    "stylesheet": "",
		    "darkSchemeBackgroundColor": "$web_bg",
		    "darkSchemeTextColor": "$web_fg",
		    "lightSchemeBackgroundColor": "$l_bg",
		    "lightSchemeTextColor": "$l_fg",
		    "scrollbarColor": "",
		    "selectionColor": "$fill",
		    "styleSystemControls": false,
		    "lightColorScheme": "Default",
		    "darkColorScheme": "Default",
		    "immediateModify": false
		  }
		}
	END
	;;
"")
	echo "$theme"
	for n in bg fg cursor surface surface_hi surface_top chrome dim accent accent_soft fill ink second red green border window_border; do
		eval "swatch $n \$$n"
	done
	echo
	i=0
	while [ $i -le 15 ]; do
		eval "swatch color$i \$color$i"
		i=$((i + 1))
	done
	;;
*)
	echo "usage: palette.sh [kitty | fuzzel | qt6ct | gtk3 | gtk4 | waybar | dunst | zathura | hyprland | hyprlock | quickshell | spicetify | zen | zen-content | nvim | dark-reader]" >&2
	exit 1
	;;
esac
