# Erzeugt public/apple-touch-icon.png aus dem Favicon – das Bild, das iOS (und
# manches Android) zeigt, wenn jemand die Seite auf den Startbildschirm legt.
#
# Aufruf aus dem Projektverzeichnis heraus:
#
#     powershell -ExecutionPolicy Bypass -File werkzeug/touch-icon.ps1
#
# 180x180 ist die Größe, die aktuelle iPhones verlangen. iOS rundet die Ecken
# selbst ab und füllt Transparentes schwarz – deshalb bekommt das Bild einen
# eigenen Grund in Nuln Oil (wie die Seite) und etwas Rand, damit nichts von
# der Rundung angeschnitten wird.
#
# Das Favicon ist nur 125x125 groß und wird hier leicht hochskaliert. Gibt es
# irgendwann eine größere Vorlage, gehört sie hier als Quelle eingetragen.

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$wurzel = Split-Path -Parent $PSScriptRoot
$quelle = Join-Path $wurzel 'public/favicon.png'
$ziel = Join-Path $wurzel 'public/apple-touch-icon.png'

$groesse = 180
$motiv = 148 # Kantenlänge des Favicons im Bild, der Rest ist Rand

$fav = [System.Drawing.Image]::FromFile($quelle)
$b = New-Object System.Drawing.Bitmap $groesse, $groesse
$g = [System.Drawing.Graphics]::FromImage($b)
$g.InterpolationMode = 'HighQualityBicubic'
$g.SmoothingMode = 'AntiAlias'
$g.PixelOffsetMode = 'HighQuality'

$g.Clear([System.Drawing.ColorTranslator]::FromHtml('#181818')) # Nuln Oil

$versatz = [int](($groesse - $motiv) / 2)
$g.DrawImage($fav, $versatz, $versatz, $motiv, $motiv)

$g.Dispose()
$fav.Dispose()
$b.Save($ziel, [System.Drawing.Imaging.ImageFormat]::Png)
$b.Dispose()

Write-Output "geschrieben: $ziel"
