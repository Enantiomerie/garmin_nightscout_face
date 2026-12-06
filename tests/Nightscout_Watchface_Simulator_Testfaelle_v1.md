# Nightscout Watchface: Simulator-Testfälle v1

Diese Datei ist die Abnahmeliste für den Garmin Connect IQ Simulator mit Zielgerät `vivoactive5`.

## Gemeinsame Voraussetzungen
- SDK: Garmin Connect IQ SDK 9.3.0
- OpenJDK 21
- Zielprodukt: `vivoactive5`
- Minimales Connect IQ API-Level: 5.1.0
- Stufe 0 deklariert keine App-Berechtigungen
- Die manifest UUID darf bei dieser Abnahme nicht neu erzeugt werden, wenn das Manifest sie bereits enthält

## Stufe 0
- [ ] Produktionsprojekt ist vollständig und konsistent aus App, View, Manifest, Jungle und benötigten Ressourcen buildbar
- [ ] Keine absichtlich unvollständige Zwischendatei wurde als Abnahmebuild verwendet
- [ ] Produktionsbuild erfolgreich
- [ ] Nach jeder materiellen Monkey-C-Änderung erfolgte eine erneute Kompilierung
- [ ] Simulator startet auf `vivoactive5`
- [ ] Schwarzer Hintergrund
- [ ] Die aktuelle Uhrzeit ist weiß und zentriert
- [ ] Stunden und Minuten werden zweistellig dargestellt
- [ ] In der 12-Stunden-Geräteeinstellung wird kein AM/PM angezeigt
- [ ] In der 24-Stunden-Geräteeinstellung werden ebenfalls zweistellige Stunden und Minuten angezeigt
- [ ] Die Anzeige verwendet den normalen Watch-Face-Lebenszyklus und keinen Timer
- [ ] Keine XML-Layout-Ressource wird verwendet; die Zeichnung erfolgt direkt über `Graphics.Dc`
- [ ] Keine Exception und kein Speicherfehler
- [ ] Kann der Simulator nicht gestartet werden, bleibt Stufe 0 blockiert, bis Michael den manuellen Simulatorcheck durchgeführt hat

Ein erfolgreicher Build ist für sich allein keine vollständige Stufe-0-Abnahme.

## Spätere Pflichtfälle
- Normalansicht mg/dL und mmol/L
- CGM genau 15 Minuten alt: nicht OLD
- CGM 16 Minuten alt: OLD, durchgestrichen, Uhr-Overlay
- kein neuer SGV mit RAM-Wert: durchgestrichener letzter Wert plus Fehler-/Frageoverlay
- kein neuer SGV nach Neustart: leeres CGM-Feld plus Overlay
- Telefonfehler: Kette endet bei Telefon
- Nightscout-Fehler: Kette endet bei Nightscout
- Datenquelle OLD, WARNING und ERROR
- Pumpendaten OLD und kritische Pumpenansicht
- Reservoir 0 U und 20 U
- fünf Batteriestufen plus unbekannt
- vier Always-on-Gruppenpositionen

## Stufe 1: statische Layoutvorschau

`PREVIEW_SCENARIO` in `source/WatchData.mc` wählt den zu zeichnenden statischen Zustand:

- `0`: Normalansicht
- `1`: CGM-Daten OLD
- `2`: WARNING-Zustand
- `3`: Nightscout-Verbindung ERROR
- `4`: kritischer Pumpenzustand
- `5`: unbekannte Daten- und Batteriezustände

Für jeden Wert Produktionsbuild ausführen, das Watchface auf `vivoactive5` starten und die sichtbaren Symbole und Texte prüfen. Die Vorschau enthält keine Netzwerkverbindung oder echten Patientendaten.
