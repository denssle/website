#!/usr/bin/env bash
# Erzeugt die Vorschaubilder für die Karte in sozialen Netzen (og:image) –
# eines je Sprache, 1200x630. Das ist das Format, das LinkedIn, Facebook und Co.
# als große Karte ausspielen; kleinere Bilder landen als Briefmarke neben dem
# Text.
#
# Aufruf aus dem Projektverzeichnis heraus, unter Linux wie unter Windows
# (Git Bash):
#
#     bash werkzeug/vorschaubild.sh
#
# Das Bild ist eine kleine Webseite (werkzeug/vorschaubild.html), von der ein
# Headless-Browser ein Bildschirmfoto macht. Genommen wird, was da ist:
# Chromium/Chrome, Edge (unter Windows immer vorhanden) oder Firefox.
#
# Die Bilder gehen nach public/vorschaubild.png und public/en/vorschaubild.png
# und werden von dort mit deployt. Danach ansehen und mit committen.
#
# ACHTUNG: Die Domain steht im Bild. Zieht die Seite um, muss sie hier wie in
# den absoluten URLs der Kopfdaten mitgezogen werden.

set -euo pipefail

wurzel=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
domain='enzlor.de'

# Je Sprache: Kürzel, Augenbraue, Unterzeile, Ziel. Der Name steht in der Vorlage.
fassungen=(
	'de|Projekte|Webanwendungen, Discord-Bot und zwei Spiele.|public/vorschaubild.png'
	'en|Projects|Web apps, a Discord bot and two games.|public/en/vorschaubild.png'
)

# Unter Windows (Git Bash) wollen die Browser Windows-Pfade sehen.
windows=false
case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*) windows=true ;; esac

nativ() { if $windows; then cygpath -w "$1"; else printf '%s' "$1"; fi; }
datei_url() { if $windows; then printf 'file:///%s' "$(cygpath -m "$1")"; else printf 'file://%s' "$1"; fi; }

browser=''
art=''
for kandidat in chromium chromium-browser google-chrome google-chrome-stable msedge; do
	if command -v "$kandidat" >/dev/null 2>&1; then browser=$(command -v "$kandidat"); art=chromium; break; fi
done
if [ -z "$browser" ] && $windows; then
	for kandidat in \
		"$(cygpath -u "${PROGRAMFILES:-C:\\Program Files}")/Google/Chrome/Application/chrome.exe" \
		"$(cygpath -u "${PROGRAMFILES:-C:\\Program Files}")/Microsoft/Edge/Application/msedge.exe" \
		"/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"; do
		if [ -x "$kandidat" ]; then browser=$kandidat; art=chromium; break; fi
	done
fi
if [ -z "$browser" ] && command -v firefox >/dev/null 2>&1; then
	browser=$(command -v firefox); art=firefox
fi
if [ -z "$browser" ]; then
	echo 'Kein Browser gefunden (Chromium, Chrome, Edge oder Firefox).' >&2
	exit 1
fi
echo "Browser: $browser"

arbeit=$(mktemp -d)
trap 'rm -rf "$arbeit"' EXIT

# Platzhalter ersetzen. Kein sed: Die Texte dürfen Schrägstriche und & enthalten.
fuellen() {
	local inhalt
	inhalt=$(<"$wurzel/werkzeug/vorschaubild.html")
	inhalt=${inhalt//'{{LANG}}'/$1}
	inhalt=${inhalt//'{{AUGE}}'/$2}
	inhalt=${inhalt//'{{UNTER}}'/$3}
	inhalt=${inhalt//'{{DOMAIN}}'/$domain}
	printf '%s\n' "$inhalt"
}

for fassung in "${fassungen[@]}"; do
	IFS='|' read -r sprache auge unter ziel <<<"$fassung"
	seite="$arbeit/vorschau-$sprache.html"
	bild="$arbeit/vorschau-$sprache.png"
	fuellen "$sprache" "$auge" "$unter" >"$seite"

	if [ "$art" = chromium ]; then
		"$browser" --headless=new --disable-gpu --hide-scrollbars \
			--force-device-scale-factor=1 --window-size=1200,630 \
			--user-data-dir="$(nativ "$arbeit/profil")" \
			--screenshot="$(nativ "$bild")" "$(datei_url "$seite")" >/dev/null 2>&1
	else
		mkdir -p "$arbeit/profil"
		"$browser" --headless --no-remote --profile "$(nativ "$arbeit/profil")" \
			--window-size 1200,630 --screenshot "$(nativ "$bild")" \
			"$(datei_url "$seite")" >/dev/null 2>&1
	fi

	if [ ! -s "$bild" ]; then
		echo "Kein Bild entstanden für $sprache." >&2
		exit 1
	fi
	cp "$bild" "$wurzel/$ziel"
	echo "geschrieben: $ziel"
done
