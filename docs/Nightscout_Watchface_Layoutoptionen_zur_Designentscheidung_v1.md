# Nightscout Watchface: Layoutoptionen zur Designentscheidung v1

## Status

Die vier Ansichten sind Designentwürfe mit synthetischen Beispieldaten, keine Garmin-Simulatorbilder. Vor Stufe 1 ist eine Layoutvariante freizugeben.

## Option 1: CGM im Fokus

Großer CGM-Wert im oberen Zentrum, kleinere Uhrzeit darüber, Delta und Alter unmittelbar darunter, Verlauf in der Mitte, Therapiedaten und Gerätezustände unten.

**Empfehlung:** beste Ausgangsbasis, weil CGM die Hauptfunktion ist. SA, CA und RA sollten in eine gemeinsame untere Zeile statt neben den CGM-Wert.

## Option 2: Uhrzeit im Fokus

Sehr große Uhrzeit, mittelgroßer CGM-Wert darunter, Verlauf und Statuswerte im unteren Bereich.

**Geeignet wenn:** das Watchface primär als Alltagsuhr wirken soll.

## Option 3: Geteilte Ansicht

CGM links, Basal/IOB/COB rechts, Verlauf darunter.

**Risiko:** hohe Informationsdichte und kleinere Schrift auf 390 × 390 Pixeln.

## Option 4: Reduzierte Ansicht

Große Uhrzeit und großer CGM-Wert, deutlich zurückgenommene Zusatzwerte.

**Risiko:** wenig Platz für Diagnosekette, Komponentenalter und Warnzustände.

## Freigabevorschlag

Option 1 als Basis mit folgender Reihenfolge:

1. Uhrzeit oben.
2. CGM-Wert und Richtung zentral.
3. Delta und CGM-Alter direkt darunter.
4. Punkteverlauf in der Mitte.
5. Basal, IOB und COB darunter.
6. Reservoir und Batterien am unteren Rand.
7. SA, CA und RA in einer gemeinsamen unteren Zeile.
8. Diagnosekette nur bei ERROR, WARNING oder OLD und dann anstelle eines Teils der unteren Statuszeilen.
