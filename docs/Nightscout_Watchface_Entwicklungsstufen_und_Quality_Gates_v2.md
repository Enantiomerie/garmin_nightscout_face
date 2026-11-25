# Nightscout Watchface: Entwicklungsstufen und Quality Gates v2

| Stufe | Inhalt | Dein Abnahmepunkt |
|---:|---|---|
| 0 | Toolchain, Manifest, Jungle, leeres Watchface | Build und Simulatorstart auf `vivoactive5` funktionieren |
| 1 | statisches Layout, DisplayState, alle Diagnosebilder | Layout und Symbole verständlich |
| 2 | Settings und Einheiten | Werte, Sichtbarkeit und Farben stimmen |
| 3 | JWT, Entries, Verlauf, OLD, RAM-Fallback | echte CGM-Daten ohne Credential-Leak |
| 4 | Coordinator, DeviceStatus 1, Profile 1 | 60-Sekunden-Zyklus und Teilfehler stabil |
| 5 | Basal, IOB, COB, Batterien, Reservoir, Pumpenalarm | 0-vs-fehlend und kritische Zustände korrekt |
| 6 | Treatments, SA/CA/RA, Pagination | reale AAPS-Eventtypen verifiziert |
| 7 | vereinfachte Diagnosekette | Handlungsbedarf und grober Fehlerort klar |
| 8 | Always-on, vollständige Tests, Release | alle Tests grün und reale Uhr geprüft |

## Verbindliche Stufe-0-Definition

- Toolchain: Garmin Connect IQ SDK 9.3.0, OpenJDK 21, Zielprodukt `vivoactive5`, minimales Connect IQ API-Level 5.1.0.
- Stage 0 deklariert keine App-Berechtigungen. `Communications` wird erst in Stufe 3 zusammen mit der ersten HTTP-Implementierung ergänzt.
- Stage-0-Dateien: `manifest.xml`, `monkey.jungle`, `source/NightscoutWatchFaceApp.mc`, `source/NightscoutWatchFaceView.mc`, nur strikt für Manifest oder Ressourcencompiler benötigte Ressourcen sowie `.gitignore`, falls fehlend oder unvollständig.
- Keine XML-Layout-Ressource. Die Anzeige wird direkt mit `Graphics.Dc` gezeichnet.
- Die Manifest-UUID wird nur einmal erzeugt, wenn kein Manifest existiert. Eine vorhandene UUID bleibt unverändert.

## Kompilierungs- und Abnahmeregeln

- Die erste Kompilierung erfolgt erst, wenn App, View, Manifest, Jungle und benötigte Ressourcen einen zusammenhängend buildbaren Projektstand bilden.
- Absichtlich unvollständige Zwischendateisätze werden nicht kompiliert.
- Nach der ersten erfolgreichen Kompilierung wird nach jeder materiellen Monkey-C-Änderung kompiliert.
- Die Simulatorvalidierung auf `vivoactive5` ist für die vollständige Stufe-0-Abnahme verpflichtend.
- Kann der Agent den Simulator nicht starten, bleibt Stufe 0 blockiert, bis Michael die manuelle Prüfung durchgeführt hat.
- Ein erfolgreicher Build allein ist keine vollständige Stufe-0-Abnahme.

## Stufe-0-Uhrzeit

- Die Uhrzeit verwendet die Gerätepräferenz für 12/24 Stunden.
- Stunde und Minute werden in beiden Modi zweistellig gerendert.
- Es wird kein AM/PM angezeigt.
- Der normale Garmin Watch-Face-Lebenszyklus wird verwendet.
- Es wird kein Timer erstellt.

## Monkey-C-Regeln

- Code muss idiomatisches Monkey C sein und dokumentierte `Toybox`-APIs verwenden.
- JavaScript-, TypeScript-, Java-, Kotlin- und C#-Konstrukte, die in Monkey C nicht existieren, sind ausdrücklich verboten.
- Compiler- und Simulatorergebnisse sind autoritativ.

Die Terminologie bleibt verbindlich: `OLD`, nicht `STALE`. Die vereinfachte Diagnosekette lautet `Watch -> Phone -> Nightscout -> Source` mit CGM- und Pumpenindikatoren. `nightscoutToEntries` wird nicht verwendet.
