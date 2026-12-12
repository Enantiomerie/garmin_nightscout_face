# Nightscout Watchface: Manuelle Abnahmecheckliste v1

## Verbindliche Voraussetzungen
- Garmin Connect IQ SDK 9.3.0
- OpenJDK 21
- Zielprodukt `vivoactive5`
- Minimales Connect IQ API-Level 5.1.0
- Stage 0: keine App-Berechtigungen
- `Communications` erst ab Stufe 3 zusammen mit der ersten HTTP-Implementierung

## Stufe-0-Abnahme

- [ ] Produktionsbuild erfolgreich
- [ ] App, View, Manifest, Jungle und benötigte Ressourcen bilden einen zusammenhängenden buildbaren Projektstand
- [ ] Die erste Kompilierung erfolgte nicht mit einem absichtlich unvollständigen Zwischensatz
- [ ] Nach jeder materiellen Monkey-C-Änderung wurde kompiliert
- [ ] Unit-Tests: failed=0, errors=0, falls für den jeweiligen Stufenstand vorgesehen
- [ ] Simulator startet mit `vivoactive5`
- [ ] Michael hat die manuelle Prüfung durchgeführt, falls der Agent den Simulator nicht starten konnte
- [ ] Ein erfolgreicher Build wird nicht als vollständige Stufe-0-Abnahme gewertet
- [ ] Uhrzeit nutzt die Gerätepräferenz 12/24 Stunden
- [ ] Stunden und Minuten sind zweistellig
- [ ] Kein AM/PM wird angezeigt
- [ ] Normaler Garmin-Watch-Face-Lebenszyklus verwendet
- [ ] Kein Timer verwendet
- [ ] Keine XML-Layout-Ressource verwendet
- [ ] Zeichnung direkt mit `Graphics.Dc`
- [ ] Bestehende Manifest-UUID bleibt erhalten; keine erneute Erzeugung
- [ ] Speicherlimit eingehalten
- [ ] keine Credentials oder Developer Keys im Repository
- [ ] keine medizinischen Daten persistent gespeichert
- [ ] 60-Sekunden-Abrufzyklus eingehalten
- [ ] Diagnose zeigt nur groben, belastbaren Fehlerort
- [ ] Layoutfreigabe umgesetzt
- [ ] reale AndroidAPS-Feldnamen und Treatment-Eventtypen dokumentiert
