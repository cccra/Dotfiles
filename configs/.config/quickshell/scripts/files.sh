#!/bin/sh
# Find files and folders in the home folder by name, and open them.
#   files.sh find WORD [WORD...]   those with every word in their name: "changed<TAB>type<TAB>path"
#                                  lines, last changed first. What is hidden, ignored by git or in
#                                  ~/.config/nvim/ignore, the list that Neovim's search has, is left out
#   files.sh open PATH             a folder in lf, text in the editor, and the rest in its own app

mode=$1
shift

case $mode in
	find)
		word=$1
		shift
		for more; do
			shift
			set -- "$@" --and "$more"
		done
		cd || exit   # fd is not given the path, as the patterns with a slash match only relative ones
		timeout 5 fd --ignore-case --fixed-strings --type file --type directory \
			--ignore-file "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/ignore" \
			"$@" --exec-batch stat --printf '%Y\t%F\t%n\n' ';' -- "$word" |
			sed "s|\t\./|\t$HOME/|" | sort -rn | head -n 200 ;;
	open)
		case $(file --brief --mime-type --dereference -- "$1") in
			inode/directory) exec kitty -1 --app-id kitty-lf -e lf -- "$1" ;;
			text/html | image/*) exec xdg-open "$1" ;;
			text/* | application/json | application/toml | application/javascript | application/x-shellscript | inode/x-empty)
				editor=${EDITOR:-nvim}
				exec kitty -1 --app-id "kitty-${editor##*/}" -e "$editor" -- "$1" ;;
			*) exec xdg-open "$1" ;;
		esac ;;
	*) sed -n '2,7s/^# \{0,1\}//p' "$0" >&2; exit 1 ;;
esac
