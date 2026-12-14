#!/bin/sh
# Link every LibreWolf profile's chrome/ dir to the yadm-tracked one.
set -eu

src="$HOME/.mozilla/firefox/userChrome"
base="$HOME/.librewolf"
ini="$base/profiles.ini"

[ -f "$ini" ] || exit 0

awk -F= '
  /^\[/ { if (path != "") print rel "\t" path; path = ""; rel = 1 }
  $1 == "Path" { path = substr($0, 6) }
  $1 == "IsRelative" { rel = $2 }
  END { if (path != "") print rel "\t" path }
' "$ini" | while IFS="$(printf '\t')" read -r rel path; do
	[ "$rel" = 1 ] && dir="$base/$path" || dir="$path"
	[ -d "$dir" ] || continue
	chrome="$dir/chrome"
	[ "$(readlink "$chrome" 2>/dev/null)" = "$src" ] && continue
	if [ -e "$chrome" ] || [ -L "$chrome" ]; then
		rm -rf "$chrome.bak"
		mv "$chrome" "$chrome.bak"
	fi
	ln -s "$src" "$chrome"
	echo "librewolf: linked $chrome"
done
