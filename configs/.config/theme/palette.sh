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
	accent_soft="#4d453c"   # behind amber glyphs
	accent_track="#4d453c"  # the unfilled part of sliders, meters and gauges, and lit workspaces
	second="#90c3d5"
	red="#e78284"
	on_red="#131111"
	green="#a6d189"
	border="#ccba9a"        # focused window
	border_idle="#484848"   # other windows
	window_border="#484848" # panels
	# ── Websites (Dark Reader) ──
	# Grey text on a page takes the hue and saturation of web_fg, so it is a muted
	# cream: a saturated one turns greys yellow.
	web_bg="$bg"
	web_fg="#d5c7b0"
	web_link="#c99a5b"      # softer than $accent, which glares at the size of a heading
	web_visited="#a97b86"
	code_fg="$web_fg"       # Neovim
	board_light="#c2a985"   # the squares on Lichess
	board_dark="#8c7257"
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
	accent_track="#d3c19b"  # neutral, so that $fill stands out beside it; $accent and $chrome read on it
	second="#2d6b82"
	red="#b03a3c"
	on_red="#faf1dc"
	green="#4b7324"
	border="#826849"
	border_idle="$surface_top"
	window_border="#c5b18b"
	# ── Websites (Dark Reader) ──
	web_bg="$bg"
	web_fg="#30261f"   # darker than $fg: Dark Reader lightens the text of most pages
	web_link="$accent"
	web_visited="$color5"
	code_fg="$fg"           # Neovim
	board_light="#ebd8c0"   # not a shade of the white pieces: solid text tells them apart by it
	board_dark="#c09a6b"
}

# ── Shared by both ──────────────────────────────────────────────────
fill="#ffb64d"
ink="#131111"
# The chess pieces on Lichess. The greys of each side run between these two, as in Lichess's own.
# The cream is a little paler than the light theme's $bg: were that a shade of it, solid text
# would take the page for a piece.
pieces_white="#0a0502 #fdf5e4"
pieces_black="#080301 #8a7465"
piece_white="#fdf5e4"        # what else stands for white and black there, each from its pieces
piece_black="#251c17"
piece_draw="#80614b"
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

# A colour as three numbers, for CSS that adds an opacity.
rgb() { printf '%d, %d, %d' "0x$(echo "$1" | cut -c2-3)" "0x$(echo "$1" | cut -c4-5)" "0x$(echo "$1" | cut -c6-7)"; }

# A colour with some of another over it, as a browser draws it.
over() { # colour, the one over it, percent
	printf '#'
	for i in 2-3 4-5 6-7; do
		printf '%02x' $(((0x$(echo "$1" | cut -c$i) * (100 - $3) + 0x$(echo "$2" | cut -c$i) * $3 + 50) / 100))
	done
}

# A CSS filter that draws greys in the colours between two others.
duotone() { # the darkest, the lightest, how much brighter the greys get first
	printf "url(\"data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg'><filter id='f' color-interpolation-filters='sRGB'>"
	printf "<feColorMatrix type='saturate' values='0'/><feComponentTransfer>"
	for part in R G B; do printf "<feFunc%s type='linear' slope='%s'/>" "$part" "$3"; done
	printf "</feComponentTransfer><feComponentTransfer>"
	for part in R:2-3 G:4-5 B:6-7; do
		i=${part#*:}
		awk -v part="${part%:*}" -v a=$((0x$(echo "$1" | cut -c$i))) -v b=$((0x$(echo "$2" | cut -c$i))) \
			'BEGIN { printf "<feFunc%s type=\047table\047 tableValues=\047%.4f %.4f\047/>", part, a / 255, b / 255 }'
	done
	printf "</feComponentTransfer></filter></svg>#f\")"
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
	[ "$theme" = light ] && back=a1 || back=bf   # these look equally see-through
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
		  name             = "$theme",
		  active_border    = "rgba($(hx "$border")ff)",
		  inactive_border  = "rgba($(hx "$border_idle")ff)",
		  background       = 0x$(hx "$bg"),
		  text             = 0x$(hx "$code_fg"),
		  -- The chessboard on Lichess: the darkest and lightest colour of the white pieces and
		  -- of the black ones, and the squares, plain and after a move.
		  pieces           = { $(for c in $pieces_white $pieces_black; do printf '0x%s, ' "$(hx "$c")"; done)},
		  squares          = {
		    0x$(hx "$board_light"), 0x$(hx "$board_dark"),
		    0x$(hx "$(over "$board_light" "$fill" 40)"), 0x$(hx "$(over "$board_dark" "$fill" 40)"),
		  },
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
		  "surface": "$surface",
		  "surfaceHi": "$surface_hi",
		  "fg": "$chrome",
		  "dim": "$dim",
		  "accent": "$accent",
		  "accentSoft": "$accent_soft",
		  "accentTrack": "$accent_track",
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
	# claude.ai, which Dark Reader leaves alone so that designs keep their own
	# colours. These are Claude's own variables: if it renames them, it only goes
	# back to its own look. Designs are drawn in frames from claudeusercontent.com,
	# which this must never name. The page says whether it is light, dark or follows
	# the desktop, and so can a part of it.
	echo '@-moz-document domain("claude.ai") {'
	for set in light dark; do
		$set
		vars=$(while read -r name value; do
			echo "    --$name: $value !important;"
		done <<-END
			cds-surface-0 $bg
			cds-surface-1 $bg
			cds-surface-2 $surface
			cds-surface-3 $surface
			cds-surface-sidebar $surface
			cds-surface-popover $([ "$set" = dark ] && echo "$surface_hi" || echo "$surface")
			cds-wash-ink $fg
			cds-neutral-900 $fg
			cds-border $surface_top
			cds-fill-ghost-hover color-mix(in srgb, $fg 6%, transparent)
			cds-fill-ghost-hover--mix $fg 6%
			cds-fill-ghost-selected color-mix(in srgb, $fg 12%, transparent)
			cds-fill-ghost-selected--mix $fg 12%
			cds-fill-primary $fill
			cds-fill-primary-hover color-mix(in srgb, $fill 88%, $ink)
			cds-on-primary $ink
			cds-text-primary $fg
			cds-text-secondary $chrome
			cds-text-muted $chrome
			cds-text-placeholder $dim
			cds-text-accent $accent
			cds-role-accent-450 $accent
			cds-role-accent-fill $fill
			cds-role-accent-fill-hover color-mix(in srgb, $fill 88%, $ink)
			cds-role-accent-on $ink
			cds-chat-composer-link $accent
			cds-chat-composer-link-hover $accent
		END
		)
		# As on the page itself, a part inside a dark one is dark.
		part=".cds-root:not([data-mode]$([ "$set" = light ] && echo ', [data-mode=dark] *'))"
		echo "  [data-mode=$set] $part, .cds-root[data-mode=$set], .cds-dark-scope[data-mode=$set] {"
		echo "$vars"
		echo "  }"
		echo "  @media (prefers-color-scheme: $set) {"
		echo "    [data-mode=system] $part, .cds-root[data-mode=system], .cds-root:not([data-mode], [data-mode] *) {"
		echo "$vars" | sed 's/^/  /'
		echo "    }"
		echo "  }"
	done
	# The sidebar and cards, which have fixed colours of their own.
	cat <<-END
		  .dframe-root:is(.cds-root, .cds-root *) {
		    --df-z2: from var(--cds-surface-popover) h s l !important;
		    &, .dframe-sidebar, .dframe-card {
		      --df-sidebar-bg: var(--cds-surface-sidebar) !important;
		    }
		  }
		}
	END
	# lichess.org, which Dark Reader also leaves alone, as it would recolour the board.
	# First the variables of the Prettier Lichess extension, some with a copy as
	# numbers, and then Lichess's own, for what the extension leaves as it is.
	# The board has our colours unless the extension is set to Lichess's own.
	board=':root:not([data-prettierlichess-native-board])'
	echo '@-moz-document domain("lichess.org") {'
	for set in light dark; do
		$set
		if [ "$set" = light ]; then
			raised=$surface darker=white lighter=black
		else
			raised=$surface_hi darker=black lighter=white
		fi
		echo "  @media (prefers-color-scheme: $set) {"
		echo "    :root {"
		echo "      color-scheme: $set !important;"
		while read -r name value; do
			echo "      --$name: $value !important;"
			echo "      --${name}RGB: $(rgb "$value") !important;"
		done <<-END
			primaryColor $accent
			secondaryColor $second
			tertiaryColor $red
			backgroundColor $bg
			surfaceColor $surface
			surfaceColorHover $surface_hi
			defaultWhite $fg
			textColor $chrome
			arrowPrimary $color2
			arrowSecondary $accent
			arrowTertiary $color1
			arrowAlternate $second
			lastMove $fill
		END
		while read -r name value; do
			echo "      --$name: $value !important;"
		done <<-END
			preMove $second
			moveIndicator ${ink}59
			main-shadow none
			c-bg $surface
			c-bg-page $bg
			c-body-gradient $bg
			c-bg-mid $surface
			c-bg-low $surface_hi
			c-bg-popup $raised
			c-bg-header-dropdown $raised
			c-bg-zebra $surface
			c-bg-zebra2 $surface_hi
			c-bg-input $bg
			c-page-input $bg
			c-bg-variation $surface_hi
			c-metal-top $surface_hi
			c-metal-bottom $surface_hi
			c-metal-top-hover $surface_top
			c-metal-bottom-hover $surface_top
			c-pool-button $surface
			c-shade $surface_top
			c-border $surface_top
			c-border-page $surface_top
			c-border-light $window_border
			c-dimmer $darker
			c-clearer $lighter
			c-font $fg
			c-font-page $chrome
			c-font-dim $chrome
			c-font-dimmer $dim
			c-font-clear $fg
			c-font-clearer $fg
			c-font-shadow transparent
			c-primary $accent
			c-secondary $green
			c-accent $color9
			c-brag $accent
			c-fancy $color5
			c-good $green
			c-bad $red
			c-inaccuracy $second
			c-mistake $accent
			c-blunder $red
			c-brilliant $color14
			c-interesting $color5
			c-over $bg
		END
		echo "    }"
		cat <<-END
			    $board {
			      --boardLight: $board_light !important;
			      --boardDark: $board_dark !important;
			      --coordLight: $piece_white !important;
			      --coordDark: $piece_black !important;
			    }
			    /* What the LiChess Tools extension adds with colours of its own. */
			    .lichessTools-chapterControls [role="footer"],
			    .gamebook-edit .lichessTools-gamebookHeader,
			    .lichessTools-analysisPopup :is(.analyse__tools, .analyse__controls) { background: $surface !important; }
			    .lichessTools-dialog .dialog-header { background: $surface_hi !important; }
			    .lichessTools-resizeExplorer { background: $surface_top !important; }
			    .lichessTools-resizeExplorer.dragging { background: $accent !important; }
			    .lichessTools-resizeExplorer div { border-color: $dim !important; }
			    tr.lichessTools-explorerMoreGames { background: $surface_hi !important; }
			    tr.lichessTools-online { border-color: $window_border !important; }
			    .lichessTools-indentedVariations inline::before { border-color: $dim !important; }
			    .lichessTools-chapterNavigation-panel {
			      .arrow { color: $second !important; border-color: $second !important; }
			      .chapter { background: $second !important; color: $bg !important; text-shadow: none !important; }
			      .chapter.current { background: $fill !important; color: $ink !important; border-color: $accent !important; box-shadow: none !important; }
			      .link { background: $second !important; }
			    }
			    .lichessTools-onlineFriends {
			      .data-count::after { background: $fill !important; color: $ink !important; }
			      .user-link::before, > a.lichessTools-somePlaying, a.lichessTools-playing icon::before { color: $accent !important; }
			      a:hover icon::before { color: $green !important; }
			    }
			    a.lichessTools-tv, .lichessTools-dialog a.help-button:hover, .lichessTools-euweKramer:hover,
			    .tview2 move.lichessTools-bookmark bookmark label { color: $accent !important; }
			    .lichessTools-dialog a.help-button, a.lichessTools-analysisPopup { color: $chrome !important; }
			    .lichessTools-structure::before, .lichessTools-euweKramer, td.lichessTools-stat { color: $dim !important; }
			    td.lichessTools-explorerEval {
			      &.lichessTools-bad { color: $red !important; }
			      &:is(.lichessTools-good, .lichessTools-best) { color: $green !important; }
			      &.lichessTools-cloud { color: $second !important; }
			      &.lichessTools-engine { color: $color5 !important; }
			    }
			    .tview2 move:is(.lichessTools-transposition, .lichessTools-transpositionAll) { background: color-mix(in srgb, $green 30%, $bg) !important; }
			    .analyse__fork move { background: $surface_hi !important; }
			    .analyse__fork move:hover, .analyse__fork:not(:hover) move.selected { background: $fill !important; color: $ink !important; }
			    .lichessTools-chartInfo { filter: none !important; }
		END
		echo "  }"
	done
	# The same in light and dark: the pieces, whatever the set, and what else stands for white
	# and black. The desktop knows the colours of pieces and squares: see hyprland above.
	cat <<-END
		  $board {
		    piece.white { filter: $(duotone $pieces_white 1.065) !important; }
		    piece.black { filter: $(duotone $pieces_black 1.9) !important; }
		    square:is(.last-move, .selected) { background: $fill !important; opacity: 0.4 !important; filter: none !important; box-shadow: none !important; }
		  }
		  .eval-gauge {
		    background: linear-gradient(to bottom, $piece_black var(--eval-percent), $piece_white var(--eval-percent)) !important;
		    &::before { content: none !important; }
		    tick { border-color: $piece_draw !important; }
		    tick.zero { border-color: $fill !important; }
		    tick.lichessTools-material { border-color: #5f9e4f !important; }
		    tick.lichessTools-principled { border-color: #4b8aa3 !important; }
		  }
		  .mini-game__gauge {
		    --c-eval-mini-gauge-white: $piece_white !important;
		    --c-eval-mini-gauge-black: $piece_black !important;
		  }
		  .eval-gauge-horiz--set {
		    background: linear-gradient(var(--team-eval-direction), $piece_black var(--team-eval-percent), $piece_white var(--team-eval-percent)) !important;
		  }
		  .explorer-box {
		    .white { background: $piece_white !important; color: $piece_black !important; }
		    .black { background: $piece_black !important; color: $piece_white !important; }
		    .draws { background: $piece_draw !important; color: $piece_white !important; }
		  }
	END
	echo "}"
	;;
thunderbird | thunderbird-content)
	# userChrome.css, and userContent.css for messages and the pages in tabs. Both
	# sets: Thunderbird picks by the desktop's colour scheme. Its widgets take their
	# colours from these variables, so few rules name a widget.
	names="bg fg surface surface_hi surface_top window view chrome dim accent on_accent accent_soft second red on_red green window_border color5 color14 web_bg web_fg web_link web_visited"
	light; for v in $names; do eval "l_$v=\$$v"; done
	dark
	ld() { eval "printf 'light-dark(%s, %s)' \"\$l_$1\" \"\$$2\""; }
	# Lines of: the variable, its colour, and the one in the dark set if it differs.
	vars() {
		while read -r name l d; do
			[ -n "$name" ] && echo "  --$name: $(ld "$l" "${d:-$l}") !important;"
		done
	}
	colours() {
		vars <<-END
			layout-background-0 view
			layout-background-1 window
			layout-background-2 surface_hi
			layout-background-3 surface_hi
			layout-background-4 surface_top
			layout-color-0 fg
			layout-color-1 fg
			layout-color-2 chrome
			layout-color-3 dim
			layout-border-0 surface_top
			layout-border-1 window_border
			layout-border-2 window_border
			color-surface-base view
			color-surface-raised surface surface_hi
			color-surface-subtle surface_hi
			color-surface-lower window
			color-surface-deep surface_top
			color-surface-border surface_top
			color-surface-border-intense window_border
			color-neutral-200 surface_top
			color-text-base fg
			color-text-base-inverted on_accent
			color-text-secondary chrome
			color-text-muted dim
			color-text-disabled dim
			color-text-brand accent
			color-text-highlight accent
			color-text-warning accent
			color-text-critical red
			color-text-success green
			color-primary-soft accent_soft
			color-primary-default accent
			color-primary-hover accent
			color-primary-pressed accent
			color-success-default green
			color-success-hover green
			color-warning-soft accent_soft
			color-warning-default accent
			color-warning-hover accent
			color-critical-default red
			color-critical-hover red
			color-critical-pressed red
			color-accent-blue second
			color-accent-teal color14
			color-accent-purple color5
			color-accent-pink color5
			color-accent-orange accent
			color-white bg fg
			color-black fg bg
			color-gray-05 bg fg
			color-gray-10 surface fg
			color-gray-20 surface_hi chrome
			color-gray-30 surface_top chrome
			color-gray-40 window_border chrome
			color-gray-50 dim
			color-gray-60 chrome surface_top
			color-gray-70 chrome surface_hi
			color-gray-80 fg surface
			color-gray-90 fg bg
			color-ink-40 window_border
			color-ink-50 window_border
			input-background-color view
			input-text-background-color view
			background-color-box view
			border-color-interactive dim
			selected-item-color accent
			selected-item-text-color on_accent
			link-color accent
			button-link-text-color accent
			button-link-active-text-color accent
		END
		# Thunderbird's numbered shades, each hue in one tone.
		for n in 40 50 60 70; do
			vars <<-END
				color-red-$n red
				color-orange-$n accent
				color-amber-$n accent
				color-yellow-$n accent
				color-green-$n green
				color-teal-$n color14
				color-blue-$n second
				color-purple-$n color5
				color-magenta-$n color5
			END
		done
		vars <<-END
			color-orange-30 accent
			color-amber-30 accent
			color-yellow-30 accent
			color-blue-30 second
			color-red-30 red
		END
	}
	if [ "$1" = thunderbird ]; then
		echo ":root {"
		colours
		vars <<-END
			toolbox-background-color window
			toolbox-background-color-inactive window
			toolbox-text-color chrome
			toolbox-text-color-inactive chrome
			lwt-accent-color window
			toolbar-background-color surface_hi
			toolbar-text-color fg
			tabs-toolbar-background-color window
			chrome-content-separator-color surface_top
			search-bar-background view
			search-bar-focus-background view
			search-bar-border-color window_border
			button-hover-background-color surface_top
			button-active-background-color accent_soft
			button-destructive-text-color on_red
			sidebar-text-color chrome
			treeitem-background-hover surface_hi
			treeitem-background-selected surface_hi
			treeitem-background-active accent_soft
			treeitem-text-active fg
			folderpane-unread-count-background accent_soft
			folderpane-unread-count-text fg
			folderpane-unread-new-count-background accent
			folderpane-total-count-background surface_hi
			folderpane-total-count-text chrome
			folder-color-inbox second
			folder-color-draft color5
			folder-color-sent green
			folder-color-archive accent
			folder-color-spam red
			folder-color-trash dim
			folder-color-folder chrome
			unread-indicator-fill accent
			unread-indicator-stroke accent
			recipient-avatar-color fg
			recipient-avatar-background-color accent_soft
		END
		cat <<-END
			  --tabs-toolbar-box-shadow: none !important;
			}

			#navigation-toolbox, #compose-toolbox, #status-bar {
			  background-color: $(ld window window) !important;
			  color: $(ld chrome chrome) !important;
			}

			/* The fields of a new message. */
			.address-container, #msgSubject {
			  background-color: $(ld view view) !important;
			  color: $(ld fg fg) !important;
			}

			/* The bars above a message: blocked pictures, spam, a draft, an error. */
			notification-message[type="warning"] {
			  --message-bar-background-color: $(ld accent_soft accent_soft) !important;
			  --message-bar-text-color: $(ld fg fg) !important;
			}
			notification-message:is([type="error"], [type="critical"]) {
			  --message-bar-background-color: $(ld red red) !important;
			  --message-bar-text-color: $(ld on_red on_red) !important;
			}
			notification-message[type="success"] {
			  --message-bar-background-color: $(ld green green) !important;
			  --message-bar-text-color: $(ld bg bg) !important;
			}
		END
	else
		echo '@-moz-document url-prefix("about:"), url-prefix("chrome:") {'
		echo ":root {"
		colours
		vars <<-END
			background-color-canvas bg
			in-content-page-background bg
			in-content-page-color fg
			in-content-box-background surface
			in-content-box-info-background surface
			in-content-deemphasized-text dim
			in-content-border-color window_border
			in-content-primary-button-background accent
			in-content-primary-button-text-color on_accent
			color-accent-primary accent
			color-accent-primary-hover accent
			color-accent-primary-active accent
			button-text-color-primary on_accent
			text-color fg
		END
		echo "}"
		echo "}"
		# Messages. A sender's own colours outrank the page's, which are not !important.
		echo '@-moz-document url-prefix("imap:"), url-prefix("mailbox:"), url-prefix("news:"), url-prefix("ews:") {'
		echo ":root {"
		vars <<-END
			color-gray-90 web_bg
			color-text-base-dark web_fg
			color-text-highlight second
			color-text-highlight-dark web_link
		END
		cat <<-END
			}
			html { background-color: $(ld web_bg web_bg); color: $(ld web_fg web_fg); }
			a:link { color: $(ld web_link web_link); }
			a:visited { color: $(ld web_visited web_visited); }
			}

			/* The text of a new message, on screen only: none of it is sent. The editor
			   does not declare a colour scheme, which light-dark() needs. */
			@-moz-document url("about:blank?compose") {
			  body { background-color: $l_web_bg; color: $l_web_fg; }
			  @media (prefers-color-scheme: dark) {
			    body { background-color: $web_bg !important; color: $web_fg !important; }
			    span[_moz_quote="true"] { color: $second !important; }
			  }
			}
		END
	fi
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
claude-code)
	# Claude Code in a terminal: its ANSI theme, with the areas behind text in the
	# palette's surfaces. The ANSI greys are text colours, too close to $fg in light.
	cat <<-END
		{
		  "name": "Desktop",
		  "base": "dark-ansi",
		  "overrides": {
		    "userMessageBackground": "$surface_hi",
		    "userMessageBackgroundHover": "$surface_top",
		    "bashMessageBackgroundColor": "$surface_hi",
		    "memoryBackgroundColor": "$surface_hi",
		    "composerSidebarBackground": "$surface",
		    "selectionBg": "$surface_top"
		  }
		}
	END
	;;
claude)
	# Claude Desktop, for the mod in ~/.claude/skills/desktop-theme, which makes the
	# app's hundred colours from these. Both sets: the app picks by the desktop's
	# colour scheme. The surfaces go from the darkest up, in light too.
	#
	# The app paints nothing when any text is under 3:1. $dim is, on the dark menus,
	# so the mod's helper makes the dark muted text from the others. It also sets how
	# light each role is: fillShade 200 is $fill in dark, and a pale pink in light.
	claude_mode() { # surface-0 to surface-3, accent, more anchors
		cat <<-END
			{
			    "gray": { "anchors": {
			      "surface-0": "$1", "surface-1": "$2", "surface-2": "$3", "surface-3": "$4",
			      "text-primary": "$fg", "text-secondary": "$chrome"$6
			    } },
			    "roles": {
			      "accent": $5,
			      "danger": "$red", "success": "$green", "warning": "$accent", "pro": "$color5"
			    },
			    "git": {
			      "added": "$green", "removed": "$red", "modified": "$accent", "merged": "$color5",
			      "closed": "$red", "conflicting": "$color9", "draft": "$chrome"
			    }
			  }
		END
	}
	light; l=$(claude_mode "$window" "$view" "$view" "$view" "\"$accent\"" ", \"text-muted\": \"$dim\"")
	dark; d=$(claude_mode "$window" "$view" "$surface_hi" "$surface_hi" "{ \"seed\": \"$accent\", \"fillShade\": 200 }")
	cat <<-END
		{
		  "label": "Desktop",
		  "light": $l,
		  "dark": $d
		}
	END
	;;
whatsie)
	# WhatsApp Web, for Whatsie's custom CSS setting. Both sets: the page marks its
	# dark one with a class on the body, and Whatsie reads this file only when it
	# starts. A colour may end in two hex digits of opacity.
	for set in light dark; do
		$set
		if [ "$set" = light ]; then
			raised=$bg raised_hi=$surface wallpaper=$surface incoming=$bg
			echo ":root, body, .app-wrapper-web, .color-refresh {"
		else
			raised=$surface_hi raised_hi=$surface_top wallpaper=$bg incoming=$surface_hi
			echo ":root:has(> body.dark), body.dark, .dark .app-wrapper-web, .dark .color-refresh, .dark.color-refresh {"
		fi
		# WhatsApp's design tokens, each with a copy as numbers.
		while read -r name value; do
			echo "  --WDS-$name: $value !important;"
			echo "  --WDS-$name-RGB: $(rgb "$value") !important;"
		done <<-END
			accent $accent
			accent-deemphasized $accent_soft
			accent-emphasized $accent
			persistent-always-branded $accent
			persistent-activity-indicator $accent
			app-wash $window
			background-wash-plain $window
			background-wash-inset $window
			background-elevated-wash-plain $raised
			background-elevated-wash-inset $raised_hi
			surface-default $view
			surface-emphasized $surface_hi
			surface-elevated-default $raised
			surface-elevated-emphasized $raised_hi
			surface-highlight ${fg}1a
			surface-pressed ${fg}2e
			surface-inverse $fg
			content-default $fg
			content-deemphasized $chrome
			content-disabled $dim
			content-inverse $bg
			content-on-accent $on_accent
			content-action-default $fg
			content-action-emphasized $accent
			content-external-link $second
			content-read $second
			persistent-verified $second
			lines-divider $surface_top
			lines-outline-default $dim
			lines-outline-deemphasized $window_border
			secondary-negative $red
			secondary-negative-emphasized $red
			secondary-negative-deemphasized ${red}33
			secondary-positive $green
			secondary-positive-deemphasized ${green}33
			secondary-warning $accent
			secondary-warning-deemphasized $accent_soft
			components-surface-nav-bar $window
			components-active-list-row $surface_hi
			components-filter-surface-selected $accent_soft
			components-badge-muted $surface_top
			components-badge-muted-dot $dim
			components-message-bubble-microphone $chrome
			components-message-bubble-typing $chrome
			systems-bubble-surface-incoming $incoming
			systems-bubble-surface-outgoing $accent_soft
			systems-bubble-surface-overlay ${fg}14
			systems-bubble-surface-system $surface_hi
			systems-bubble-surface-e2e $surface_hi
			systems-bubble-surface-business $surface_hi
			systems-bubble-content-deemphasized $chrome
			systems-bubble-content-e2e $chrome
			systems-bubble-content-business $chrome
			systems-chat-background-wallpaper $wallpaper
			systems-chat-foreground-wallpaper $surface_top
			systems-chat-surface-composer $raised
			systems-chat-surface-tray $window
			systems-status-seen $dim
		END
		# Names from before the tokens, for the parts of the page that use them.
		while read -r name value; do
			echo "  --$name: $value !important;"
		done <<-END
			app-background-deeper $window
			panel-background $window
			panel-background-deep $window
			modal-backdrop-solid $window
			transient-background $window
			comments-modal-background $view
			picker-background $raised
			compose-panel-background-hover $surface_hi
			background-document-with-captions $surface_hi
			avatar-background $surface_hi
			modal-title $fg
			text-action $accent
			link-alt $accent
			icon-primary $accent
			icon-high-emphasis $accent
			icon-disabled $dim
			text-disabled $dim
			text-muted $dim
			intro-secondary $chrome
			pill-background $surface_hi
			pill-text $chrome
			chip-button-background $accent_soft
			chip-button-foreground $fg
			badge-pending $accent
			status-ring-unread $accent
			message-selection-highlight ${accent}26
			button-reject-background $surface_hi
			button-reject-background-hover $surface_top
			button-reject-hover $chrome
			notification-biz-background $surface_hi
			notification-biz-text $chrome
			notification-non-e2e-background $surface_hi
			notification-non-e2e-text $chrome
			ptt-green $accent
			ptt-blue $second
			ptt-gray $chrome
			audio-track-incoming $surface_top
			audio-track-outgoing $window_border
			audio-progress-incoming $accent
			audio-progress-outgoing $accent
			audio-progress-played-incoming $second
			audio-progress-played-outgoing $second
			spinner-incoming $dim
			spinner-outgoing $dim
			startup-icon $dim
			primary-rgb $(rgb "$fg")
			primary-strong-rgb $(rgb "$fg")
			primary-stronger-rgb $(rgb "$fg")
			secondary-rgb $(rgb "$chrome")
			icon-strong-rgb $(rgb "$chrome")
			link-rgb $(rgb "$second")
			danger-rgb $(rgb "$red")
			background-default-rgb $(rgb "$view")
			background-default-hover-rgb $(rgb "$surface_hi")
			panel-background-rgb $(rgb "$window")
		END
		echo "}"
	done
	echo "::selection { background-color: $fill; color: $ink; }"
	;;
logseq)
	# Logseq, as a theme plugin. Both sets in one file: Logseq marks the page with the
	# one it shows. `hsl` marks a colour that Logseq wants as three numbers, which awk
	# writes at the end.
	for set in light dark; do
		$set
		[ "$set" = light ] && raised=$surface || raised=$surface_hi    # menus
		mix() { printf 'color-mix(in srgb, %s %s%%, %s)' "$1" "$2" "${3:-$bg}"; }
		page="html[data-theme=$set]"
		echo "$page, $page body {"
		while read -r name value; do
			echo "  --$name: $value !important;"
		done <<-END
			lx-gray-01 $bg
			lx-gray-02 $surface
			lx-gray-03 $surface_hi
			lx-gray-04 $surface_top
			lx-gray-05 $surface_top
			lx-gray-06 $window_border
			lx-gray-07 $window_border
			lx-gray-08 $dim
			lx-gray-09 $dim
			lx-gray-10 $chrome
			lx-gray-11 $chrome
			lx-gray-12 $fg
			lx-accent-01 $(mix "$accent" 8)
			lx-accent-02 $(mix "$accent" 12)
			lx-accent-03 $(mix "$accent" 16)
			lx-accent-04 $(mix "$accent" 20)
			lx-accent-05 $(mix "$accent" 26)
			lx-accent-06 $(mix "$accent" 34)
			lx-accent-07 $(mix "$accent" 44)
			lx-accent-08 $(mix "$accent" 60)
			lx-accent-09 $accent
			lx-accent-10 $accent
			lx-accent-11 $web_link
			lx-accent-12 $accent
			rx-logseq-11 $accent
			background hsl$bg
			foreground hsl$fg
			card hsl$surface
			card-foreground hsl$fg
			popover hsl$raised
			popover-foreground hsl$fg
			primary hsl$accent
			primary-foreground hsl$on_accent
			secondary hsl$surface_hi
			secondary-foreground hsl$fg
			muted-foreground hsl$chrome
			destructive hsl$red
			destructive-foreground hsl$on_red
			border hsl$surface_top
			input hsl$window_border
			ring hsl$accent
			ls-primary-background-color $bg
			ls-secondary-background-color $surface
			ls-tertiary-background-color $surface_hi
			ls-quaternary-background-color $surface_top
			ls-table-tr-even-background-color $surface
			ls-block-properties-background-color $surface
			ls-page-properties-background-color $surface
			ls-slide-background-color $bg
			ls-active-primary-color $accent
			ls-active-secondary-color $accent
			ls-primary-text-color $fg
			ls-secondary-text-color $chrome
			ls-title-text-color $fg
			ls-left-sidebar-text-color $chrome
			ls-link-text-color $web_link
			ls-link-text-hover-color $accent
			ls-tag-text-color $second
			ls-tag-text-hover-color $second
			ls-block-ref-link-text-color $window_border
			ls-border-color $surface_top
			ls-secondary-border-color $window_border
			ls-tertiary-border-color $surface_top
			ls-guideline-color $surface_top
			ls-menu-hover-color $surface_top
			ls-a-chosen-bg $surface_top
			ls-block-bullet-color $dim
			ls-block-bullet-border-color $surface_top
			ls-block-highlight-color $accent_soft
			ls-selection-background-color $fill
			ls-selection-text-color $ink
			ls-focus-ring-color $(mix "$accent" 50 transparent)
			ls-page-checkbox-color $dim
			ls-page-checkbox-border-color $dim
			ls-page-blockquote-color $fg
			ls-page-blockquote-bg-color $surface
			ls-page-blockquote-border-color $accent
			ls-page-mark-color $ink
			ls-page-mark-bg-color $fill
			ls-page-inline-code-color $color9
			ls-page-inline-code-bg-color $surface_hi
			ls-cloze-text-color $green
			ls-icon-color $chrome
			ls-search-icon-color $chrome
			ls-search-icon-hover-color $fg
			ls-header-button-background $chrome
			ls-button-background-hsl hsl$accent
			ls-pie-bg-color $accent_track
			ls-pie-fg-color $accent
			ls-scrollbar-foreground-color $surface_top
			ls-scrollbar-background-color transparent
			ls-scrollbar-thumb-hover-color $dim
			ls-error-text-color $red
			ls-error-background-color $(mix "$red" 20)
			ls-warning-text-color $accent
			ls-warning-background-color $accent_soft
			ls-success-text-color $green
			ls-success-background-color $(mix "$green" 20)
			color-level-1 $surface
			color-level-2 $surface_hi
			color-level-3 $surface_top
			color-level-4 $window_border
			color-level-5 $dim
			color-level-6 $dim
		END
		# The hues of code, of coloured blocks and of icons.
		while read -r value names; do
			for name in $names; do
				echo "  --ls-highlight-color-$name: $(mix "$value" 25) !important;"
				echo "  --rx-$name-05: $(mix "$value" 25) !important;"
				for n in 09 10 11; do echo "  --rx-$name-$n: $value !important;"; done
				echo "  --rx-$name-10-hsl: hsl$value !important;"
			done
		done <<-END
			$red red tomato
			$color9 orange
			$accent yellow amber
			$green green grass
			$second blue sky
			$color14 cyan teal
			$color5 purple pink
			$dim gray
		END
		echo "}"
		# Menus and buttons set these again for themselves. The rest has fixed colours, or
		# shares one above with something that has to stand out more.
		cat <<-END
			$page, $page body, $page :is(.ui__dropdown-menu-content, .ui__context-menu-content, .ui__select-content, .ui__calendar, .rc-datepicker, .ui__button) {
			  --accent: hsl$surface_top !important;
			  --accent-foreground: hsl$fg !important;
			  --muted: hsl$surface_hi !important;
			}
			$page { background-color: $bg !important; color-scheme: $set; }
			$page ::selection { background-color: $fill; color: $ink; }
			$page :is(.references-blocks-item, .block-properties, .page-properties) { background-color: $surface !important; }
			$page :not(pre) > code { background-color: $surface_hi; color: $color9; }
			$page a.tag { color: $second; }
			$page ::-webkit-scrollbar { background-color: transparent !important; }
			$page :is(.ui__dialog-overlay, .ui__alert-dialog-overlay, .ui__modal-overlay) { background: $(mix "$bg" 75 transparent) !important; }
			$page .ui__modal-overlay > div { background: none !important; }
			$page .form-checkbox { background-color: transparent; border: 1.5px solid $dim; }
			$page .form-checkbox:checked { background-color: $dim; }
		END
		# Code, in the roles that Neovim's theme has.
		code="$page .CodeMirror[class*=cm-s-]"
		echo "$code { background-color: $surface; color: $fg; }"
		echo "$code .CodeMirror-gutters { background-color: $surface; }"
		echo "$code .CodeMirror-cursor { border-color: $cursor; }"
		echo "$code :is(.CodeMirror-selected, .CodeMirror-line ::selection) { background: $surface_top; color: inherit; }"
		echo "$code .CodeMirror-activeline-background { background: $surface_hi; }"
		while read -r value names; do
			echo "$code :is($names) { color: $value; }"
		done <<-END
			$dim .CodeMirror-linenumber, .cm-comment
			$fg .cm-variable, .cm-header, .cm-tag, .cm-link, .cm-quote
			$color1 .cm-keyword, .cm-bracket
			$green .cm-def, .cm-builtin
			$color6 .cm-string, .cm-string-2
			$color9 .cm-number, .cm-atom, .cm-operator, .cm-meta
			$color4 .cm-property, .cm-attribute, .cm-variable-2
			$accent .cm-type, .cm-variable-3, .cm-qualifier, .cm-special
			$red .cm-error, .cm-invalidchar
		END
	done | awk '
		function byte(s, i) { return (index("0123456789abcdef", substr(s, i, 1)) - 1) * 16 + index("0123456789abcdef", substr(s, i + 1, 1)) - 1 }
		function hsl(s,  r, g, b, max, min, d, h, l) {
			r = byte(s, 1) / 255; g = byte(s, 3) / 255; b = byte(s, 5) / 255
			max = r > g ? r : g; if (b > max) max = b
			min = r < g ? r : g; if (b < min) min = b
			d = max - min; l = (max + min) / 2
			if (d == 0) return sprintf("0 0%% %.1f%%", l * 100)
			h = max == r ? (g - b) / d + (g < b ? 6 : 0) : max == g ? (b - r) / d + 2 : (r - g) / d + 4
			return sprintf("%.1f %.1f%% %.1f%%", h * 60, d / (1 - (2 * l > 1 ? 2 * l - 1 : 1 - 2 * l)) * 100, l * 100)
		}
		{ while (match($0, /hsl#[0-9a-f]+/)) $0 = substr($0, 1, RSTART - 1) hsl(substr($0, RSTART + 4, 6)) substr($0, RSTART + RLENGTH); print }'
	;;
libreoffice)
	# For libreoffice.py, which draws the icons: their lines, what is behind them, and
	# the few colours that mean something.
	cat <<-END
		ink $fg
		paper $window
		amber $accent
		green $green
		blue $second
		red $red
	END
	;;
wallpaper)
	# For `recolour`: the neutral colours on one line, and the others on the next.
	echo "$bg $surface $surface_hi $surface_top $dim $chrome $fg"
	echo "$color1 $color2 $color3 $color4 $color5 $color6 $color9 $color10 $color12 $color14"
	;;
"")
	echo "$theme"
	for n in bg fg cursor surface surface_hi surface_top chrome dim accent accent_soft accent_track fill ink second red green border window_border; do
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
	echo "usage: palette.sh [kitty | fuzzel | qt6ct | gtk3 | gtk4 | zathura | hyprland | hyprlock | quickshell | spicetify | zen | zen-content | thunderbird | thunderbird-content | nvim | dark-reader | claude | claude-code | whatsie | logseq | libreoffice | wallpaper]" >&2
	exit 1
	;;
esac
