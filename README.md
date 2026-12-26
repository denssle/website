# Einstiegsseite

Die gemeinsame Startseite unter [enzlor.de](https://enzlor.de/) –
von hier aus sind die übrigen Projekte erreichbar.

Gedacht als **Visitenkarte**: eine Stelle, an der alle Projekte zusammenlaufen –
die auf diesem Server laufenden ebenso wie die, die es nur als Quelltext gibt.
Ein neues Projekt gehört also hierher, auch wenn es gar keine Weboberfläche hat.

HTML, CSS und ein wenig PHP – kein Build, kein Node-Prozess, kein JavaScript.
Alles was ausgeliefert wird, liegt in `public/`; ein Push auf `main` synct es
nach `~/html` auf dem Uberspace.

Das PHP ist der Besucherzähler und sonst nichts. Er ist auch der Grund für die
einzige Anforderung an den Server: **das Web-Backend für `/` muss Apache sein**
(`uberspace web backend set / --apache`), denn nur der führt die `.php`-Dateien
aus. Landet die Seite hinter einem anderen Backend, liefert sie den Quelltext
statt der Seite.

```
public/
├── index.php         Deutsche Fassung (Standard), erreichbar unter /
├── datenschutz.html  Datenschutzhinweise
├── 404.html          Fehlerseite, zweisprachig; Verweise absolut ab der Wurzel
├── zaehler.php       Besucherzähler, von beiden Startseiten eingebunden
├── .htaccess         DirectoryIndex, Fehlerseite; sperrt den direkten Aufruf von zaehler.php
├── en/
│   ├── index.php     Englische Fassung, erreichbar unter /en/
│   └── privacy.html  Datenschutz, englisch (verbindlich ist die deutsche Fassung)
├── style.css         Gestaltung für alle Seiten
├── favicon.png       Symbol im Browser-Tab
└── apple-touch-icon.png  Symbol auf dem Startbildschirm, aus dem Favicon erzeugt

werkzeug/             Bauhilfen, werden nicht ausgeliefert
├── vorschaubild.sh   erzeugt die Vorschaubilder (og:image) beider Sprachen
├── vorschaubild.html  Vorlage dazu
└── touch-icon.ps1    erzeugt apple-touch-icon.png aus favicon.png
```

**Beide Sprachfassungen sind eigenständige Dateien.** Seit dem Zähler liegt PHP
auf dem Server, gemeinsame Bausteine wären also möglich – es bleibt trotzdem bei
zwei vollständigen Dateien. Eine Seite mit einer Handvoll Projektkarten
rechtfertigt keine Schablonen; wer eine Fassung liest, sieht sie ganz. Der Preis:
eine Änderung am Inhalt muss in **beiden** Dateien passieren.

Die Sprache wird **nicht** automatisch erkannt: `/` ist immer deutsch, gewechselt
wird über den Umschalter oben rechts.

Umgekehrt gehört **nicht** jedes Projekt hierher: was nicht öffentlich sein soll,
wird hier auch nicht genannt – weder in der Übersicht noch in dieser Datei.

## Ein Projekt aufnehmen

Die Karte allein reicht nicht: Die Seite fasst ihre Projekte an mehreren Stellen
zusammen („Planer, Discord-Bot und Browserspiel“), und die müssen mitziehen. Je
Sprache, also in `index.php` **und** `en/index.php`:

1. die Projektkarte selbst
2. der Vorspann unter der Überschrift
3. `<meta name="description">`
4. `og:description`
5. `og:image:alt`

Dazu einmal für beide Sprachen:

6. die Unterzeile in `werkzeug/vorschaubild.sh` – danach `bash
   werkzeug/vorschaubild.sh` laufen lassen, die beiden neuen PNGs ansehen und
   mit committen. Das Skript läuft unter Linux wie unter Windows (Git Bash) und
   braucht nur einen Browser: Chromium/Chrome, Edge oder Firefox. Die Schrift im
   Bild kommt vom Rechner – Segoe UI unter Windows, Noto Sans unter Linux.

Wer nur die Karte ergänzt, verschickt beim Teilen weiter die alte Aufzählung.

## Farben

Die Palette stammt aus dem Bemalrezept für die **Salamanders** (Warhammer
40.000): Citadel-Farbtöne, Hex-Werte über [The Painting
Ledger](https://thepaintingledger.com/paints.html). Die Rollen folgen dem
Vorbild – Schwarz trägt, Grün handelt, Gold ziert:

| Token           | Hex       | Dose              | Rolle                        |
| --------------- | --------- | ----------------- | ---------------------------- |
| `--grund`       | `#181818` | Nuln Oil          | Seitengrund                  |
| `--karte`       | `#231F20` | Abaddon Black     | Projektkarten                |
| `--text`        | `#F5F5F0` | White Scar        | Fließtext                    |
| `--text-leise`  | `#8A8C87` | Dawnstone         | Nebensächliches              |
| `--linie`       | `#4A5055` | Eshin Grey        | Rahmen, Trennlinien          |
| `--akzent`      | `#285028` | Waaagh! Flesh     | Flächen (Hauptverweis)       |
| `--akzent-hell` | `#1A8C28` | Warpstone Glow    | Unterstreichungen            |
| `--gold`        | `#C8952A` | Retributor Armour | Kanten, Fokus, Zählerziffern |
| `--gold-hell`   | `#C8A038` | Liberator Gold    | Hover                        |
| `--live-grund`  | `#0A3818` | Caliban Green     | Status „Live"                |
| `--live-text`   | `#60C830` | Moot Green        | Status „Live"                |

**Gold nie als Fläche mit Text darauf** – dafür ist der Kontrast zu gering. Es
bleibt Kante, Ring und Ziffer.

Die Seite ist damit **nur noch dunkel**: `color-scheme: dark`, kein
`prefers-color-scheme`-Zweig mehr. Eine helle Fassung dieser Rüstung gibt es
nicht.

## Besucherzähler

Ein Aufruf zählt einmal pro Tag und Gerät; beide Sprachfassungen zahlen auf
denselben Stand ein. Wiedererkannt wird ein Gerät über einen Hash aus IP-Adresse
und Browserkennung, dessen Schlüssel täglich neu gewürfelt wird – über den
Tageswechsel hinaus bleibt nur eine Zahl übrig. Kein Cookie, kein JavaScript,
kein fremder Dienst. Fällt der Zähler aus, fehlt die Zeile im Fuß und sonst
nichts.

Der Stand liegt in `stand.json` **eine Ebene über dem DocumentRoot**, auf dem
Server also in `/var/www/virtual/<benutzer>/zaehler-daten/` – direkt neben dem
Verzeichnis, auf das `~/html` zeigt. Das ist Absicht: dort liefert der Webserver
die Datei nicht aus, und das Deployment (`rsync --delete` auf `~/html`) räumt sie
nicht weg. Sie legt sich beim ersten Aufruf selbst an; zum Zurücksetzen des
Zählers einfach löschen.

Lokal testen ohne Uberspace:

```
php -S 127.0.0.1:8000 -t public
```

Dabei entsteht `zaehler-daten/` im Projektordner (ist in `.gitignore`).

## GNU Terry Pratchett

Jede Antwort trägt den Kopf `X-Clacks-Overhead: GNU Terry Pratchett`. Er kommt
aus der `.htaccess` und gilt damit für alles, was ausgeliefert wird – auch für
CSS und Bilder, nicht nur für die beiden Startseiten. Sichtbar ist er nicht, er
wird von niemandem ausgewertet, und wenn `mod_headers` fehlt, bleibt er
kommentarlos weg (`<IfModule>`).

Er ist ein Nachruf: In Terry Pratchetts Scheibenwelt hält der Signalcode `GNU`
einen Namen in den Klackertürmen im Umlauf, statt ihn zuzustellen – „A man is
not dead while his name is still spoken.“ Mehr dazu unter
[gnuterrypratchett.com](https://gnuterrypratchett.com/).

Nachsehen lässt er sich nur auf dem Server, der eingebaute PHP-Server liest
keine `.htaccess`:

```
curl -sI https://enzlor.de/ | grep -i clacks
```
