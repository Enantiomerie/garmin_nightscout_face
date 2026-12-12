# Nightscout Watchface: Repository-Bauplan für den Coding-Agenten v5

## 1. Struktur

```text
nightscout-watchface/
|-- manifest.xml
|-- monkey.jungle
|-- .gitignore
|-- README.md
|-- source/
|   |-- NightscoutWatchFaceApp.mc
|   |-- NightscoutWatchFaceView.mc
|   |-- NightscoutClient.mc
|   |-- RequestCoordinator.mc
|   |-- WatchData.mc
|   |-- DataEvaluator.mc
|   |-- MainRenderer.mc
|   `-- SettingsRepository.mc
|-- source-tests/
|   |-- ConversionTests.mc
|   |-- CgmParsingTests.mc
|   |-- BasalTests.mc
|   |-- BatteryReservoirTests.mc
|   |-- DiagnosticTests.mc
|   `-- CoordinatorTests.mc
|-- resources/
|-- resources-test/fixtures/
`-- tests/
    |-- SimulatorScenarios.md
    `-- ManualAcceptance.md
```

**Stage-0-Dateiumschnitt:** In Stufe 0 existieren nur `manifest.xml`, `monkey.jungle`, `source/NightscoutWatchFaceApp.mc`, `source/NightscoutWatchFaceView.mc`, strikt compiler- beziehungsweise manifest-notwendige Ressourcen und `.gitignore`, falls erforderlich oder unvollständig. Es wird keine XML-Layout-Ressource angelegt; das Zeichnen erfolgt direkt mit `Graphics.Dc`.

## 2. Endpoint-Mengen

```text
Entries:      limit=50, sort$desc=date
DeviceStatus: limit=1,  sort$desc=created_at
Profile:      limit=1,  sort$desc=created_at
Treatments:   limit=50, skip=0; weitere Seiten nur für fehlende SA/CA/RA
```

## 3. Scheduler

`maybeStartFetch(nowEpoch)` liefert Boolean und startet nur bei gültiger Konfiguration, ohne aktiven Zyklus und mindestens 60 Sekunden nach letztem Start. `onUpdate()` ruft keinen Request auf.

In Stufe 0 gibt es keinen Datenerfassungs-Scheduler und keinen Timer. Die Uhrzeit nutzt den normalen Garmin Watch-Face-Lebenszyklus. Die Gerätepräferenz 12/24 Stunden bestimmt das Format; Stunden und Minuten werden zweistellig und ohne AM/PM dargestellt.

## 4. Diagnose-Datenmodell

```text
watchToPhone
phoneToNightscout
nightscoutToSource
cgmDataState
pumpDataState
```

Je Feld:

```text
state       // ERROR, WARNING, OLD, OK, UNKNOWN; PENDING nur intern
messageKey  // definierte Statusmeldung
```

Priorität: `ERROR > WARNING > OLD > OK > UNKNOWN`.

Ableitung:
- Telefon nicht erreichbar: `watchToPhone=ERROR`, Rest UNKNOWN.
- Telefon erreichbar, JWT/API gesamt fehlgeschlagen: `phoneToNightscout=ERROR`, Quelle UNKNOWN.
- Einzelcollection fehlgeschlagen: `phoneToNightscout=WARNING`; betroffener Datenzustand entsprechend WARNING/ERROR.
- Abruf erfolgreich, CGM zu alt: `cgmDataState=OLD`, `nightscoutToSource=OLD`, Transport OK.
- Pumpendaten zu alt: `pumpDataState=OLD`; Quelle OLD, sofern kein stärkerer Zustand.
- Kritische Pumpe: `pumpDataState=ERROR`, Quelle ERROR, kritische Ansicht.

## 5. Unit-Test-Vertrag

- DeviceStatus- und Profile-Parameter enthalten `limit=1`.
- SGV Zahl und numerischer String werden übernommen; keine Min-/Max-Grenze.
- null, nichtnumerisch, fehlend und `isValid=false` lösen RAM-Fallback aus.
- OLD bei CGM-Alter 16 Minuten und Grenze 15; bei 15 Minuten noch nicht OLD.
- OLD verändert nicht `phoneToNightscout=OK`.
- Jede technische Verbindung und jeder Datenzustand besitzt korrekten `messageKey`.
- Basal: `-30->70`, `0->100`, `150->250`; kein aktives Temp-Basal -> bekannte 100 %.
- Batterie- und Reservoirgrenzen vollständig.
- alte `cycleId` ignoriert; Abschluss einmalig; Deadline bewahrt Teilergebnisse.

## 6. Fixtures

```text
jwt_object.json
entries_normal.json
entries_numeric_string.json
entries_structurally_invalid.json
entries_old.json
devicestatus_current.json
devicestatus_old.json
profile_current.json
treatments_initial50.json
treatments_page2_component_events.json
```

Keine realen Credentials oder Patientendaten.

## 7. Build und Test

```text
monkeyc -f monkey.jungle -d vivoactive5 -o bin/NightscoutWatchFace.prg -y "$CIQ_DEVELOPER_KEY" -l 3 -O2
monkeyc -f monkey.jungle -d vivoactive5 -o bin/NightscoutWatchFaceTests.prg -y "$CIQ_DEVELOPER_KEY" -l 3 --unit-test
monkeydo bin/NightscoutWatchFaceTests.prg vivoactive5 -t
connectiq
monkeydo bin/NightscoutWatchFace.prg vivoactive5
```

Verbindlich:
- Garmin Connect IQ SDK 9.3.0, OpenJDK 21, Zielprodukt `vivoactive5`, minimales Connect IQ API-Level 5.1.0.
- Die erste Kompilierung erst, nachdem App, View, Manifest, Jungle und benötigte Ressourcen einen zusammenhängend buildbaren Projektstand bilden.
- Keine Kompilierung absichtlich unvollständiger Zwischendateisätze.
- Nach der ersten Kompilierung nach jeder materiellen Monkey-C-Änderung erneut kompilieren.
- Simulatorvalidierung auf `vivoactive5` ist zwingend für Stufe 0. Kann der Agent den Simulator nicht starten, bleibt Stufe 0 bis zur manuellen Prüfung durch Michael gesperrt.
- Ein Buildnachweis ersetzt nicht die Simulatorabnahme.

## 8. Coding-Agent-Regeln

- Pro Stufe nur genannte Dateien ändern.
- Vollständige Dateien, keine Fragmente.
- Keine Umbenennungen oder neue Architektur.
- Nach jeder Stufe Produktionsbuild, Unit-Tests und Simulatorfall dokumentieren.
- Offene Nightscout-Feldannahmen ausdrücklich in README festhalten.
- Stage 0 deklariert keine App-Berechtigungen. `Communications` wird nur in Stufe 3 zusammen mit der ersten HTTP-Implementierung ergänzt.
- Besteht noch kein Manifest, wird die UUID einmal erzeugt. Besteht sie bereits, bleibt sie unverändert; normale Änderungen erzeugen sie nie erneut.
- Implementierungen müssen idiomatisches Monkey C und dokumentierte `Toybox`-APIs verwenden. JavaScript-, TypeScript-, Java-, Kotlin- und C#-Konstrukte, die Monkey C nicht hat, sind verboten.
- Compiler- und Simulatorergebnisse sind autoritativ.


## Verbindliche lokale Toolchain

- Installierte und verbindliche SDK-Version: **Garmin Connect IQ SDK 9.3.0**.
- Zielprodukt: **`vivoactive5`**.
- Laufzeit: **OpenJDK 21**.
- Minimales Connect IQ API-Level: **5.1.0**.
- Ein automatischer Wechsel auf eine andere SDK-Version ist für Coding-Agent und Buildskripte untersagt.
