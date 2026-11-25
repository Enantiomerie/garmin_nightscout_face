# Nightscout Watchface: Architektur- und Umsetzungskonzept v23

## 1. Architekturprinzip

Die Implementierung trennt nur vier Laufzeitprobleme: Garmin-Lebenszyklus, asynchrone Nightscout-Kommunikation, Auswertung und unmittelbares Rendering. Keine Interfaces, Dependency Injection oder Rendererklasse je Element in der ersten Version.

## 2. Produktionskomponenten

- `NightscoutWatchFaceApp`: Einstieg, Settings laden, View erzeugen.
- `NightscoutWatchFaceView`: Lebenszyklus, Scheduler, `onUpdate()` nur Zeichnung.
- `NightscoutClient`: JWT, URL-/Parameteraufbau, API-v3-Requests und Parser.
- `RequestCoordinator`: `cycleId`, 20-Sekunden-Deadline, Teilergebnisse, einmaliger Abschluss.
- `WatchData`: `CgmHistory`, `AapsBuffer`, technischer Zustand; nur RAM.
- `DataEvaluator`: vollständiger `DisplayState` einschließlich Diagnose.
- `MainRenderer`: zeichnet nur `DisplayState`.
- `SettingsRepository`: persistente Konfiguration, keine medizinischen Daten.

## 3. Datenfluss

1. Scheduler ruft `maybeStartFetch(nowEpoch)` auf.
2. Nach 60 Sekunden und ohne aktiven Zyklus startet der Coordinator.
3. Client tauscht Read-only Token gegen JWT.
4. Entries 50, DeviceStatus 1, Profile 1 und Treatments 50 starten.
5. Gültige Teilresultate gelangen in `WatchData`.
6. Alle Endzustände oder Deadline schließen den Zyklus genau einmal.
7. Evaluator erzeugt `DisplayState`.
8. View fordert Update an; Renderer zeichnet ohne Netzwerk oder JSON-Auswertung.

## 4. Minimaler Renderer-Vertrag

```text
cgmText, cgmUnit, cgmTimestamp, cgmVisualState, cgmOverlay,
cgmStrikeThrough, deltaText, trendDirection, historyMgdl, lowMgdl, highMgdl,
basalText, iobText, cobText, componentAges, batteries, reservoir,
watchToPhone, phoneToNightscout, nightscoutToSource,
cgmDataState, pumpDataState, pumpWarningFlags, pumpCriticalReason,
alwaysOnOffsetIndex
```

Jeder Diagnosezustand enthält `state` und `messageKey`. Der Renderer leitet keine Ursache ab.

## 5. Diagnosekonzept

Die Uhr zeigt nur belastbare, handlungsorientierte Ebenen:

```text
Watch -> Phone -> Nightscout -> Source
                              |-> CGM
                              `-> Pumpe
```

Die Datenquelle steht für Sensor/Lese-App/AAPS/Synchronisierung. Diese interne Strecke wird nicht weiter aufgeteilt, weil Nightscout-Daten keine zuverlässige Einzelzuordnung erlauben.

`OLD` ist verbindlich. Es wird nicht als `STALE` bezeichnet. `OLD` ist relevant, weil ein erfolgreicher HTTP-Abruf alte Nutzdaten liefern kann. Transportzustand und Datenalter bleiben getrennt. Die vereinfachte Diagnosekette bleibt `Watch -> Phone -> Nightscout -> Source`, einschließlich CGM- und Pumpenindikatoren. `nightscoutToEntries` wird nicht verwendet.

## 6. Entwicklungs-Stufenmodell

### Stufe 0: Toolchain und leeres Repository

**Inhalt:** Garmin Connect IQ SDK 9.3.0, OpenJDK 21, API-Level 5.1.0, Developer Key außerhalb des Repositorys, `manifest.xml`, `monkey.jungle`, `vivoactive5`-Ziel und die beiden Stage-0-App-/View-Dateien. Stage 0 deklariert keine Berechtigungen.

**Ergebnis:** Das schwarze Uhrzeit-Watchface zeichnet sich direkt über `Graphics.Dc`, ohne XML-Layout. Es kompiliert als zusammenhängender Projektstand und startet im Simulator auf `vivoactive5`. Die Gerätepräferenz für 12/24 Stunden wird respektiert; Stunden und Minuten werden zweistellig ohne AM/PM dargestellt. Der normale Watch-Face-Lebenszyklus wird verwendet, kein Timer.

### Stufe 1: Statisches Watchface und DisplayState

**Inhalt:** App, View, WatchData, SettingsRepository, DataEvaluator-Grundgerüst, MainRenderer; statische Normal-, OLD-, WARNING-, ERROR- und kritische Zustände.

**Ergebnis:** vollständiges Layout ohne Netzwerk; Diagnosekette und kritische Pumpenansicht visuell prüfbar.

### Stufe 2: Einstellungen und Einheiten

**Inhalt:** Origin, Token, Auto/mg/dL/mmol/L, Low/High, Historie, Altersgrenzen, Sichtbarkeit, Uhrzeitfarbe und Always-on. Kanonische mg/dL-Umrechnung.

**Ergebnis:** Settings funktionieren; Umrechnung und Sichtbarkeit durch Unit-Tests abgesichert.

### Stufe 3: JWT und Entries

**Inhalt:** Ergänzung der `Communications`-Berechtigung zusammen mit der ersten HTTP-Implementierung: NightscoutClient, JWT-Austausch, Entries `limit=50`, Parser für Zahl/numerischen String, CGM-Historie, Trend, Delta, OLD und RAM-Fallback.

**Ergebnis:** echtes CGM und Verlauf; strukturelle Fehlerfälle reproduzierbar über Fixtures.

### Stufe 4: Coordinator und aktueller Gesamtzustand

**Inhalt:** `cycleId`, 20-Sekunden-Deadline, DeviceStatus `limit=1`, Profile `limit=1`, Teilergebnisse und alte Callbacks.

**Ergebnis:** paralleler stabiler 60-Sekunden-Zyklus; Teilfehler beeinflussen nur die betroffenen Zustände.

### Stufe 5: AAPS- und Pumpendaten

**Inhalt:** Basal, IOB, COB, Telefon-/Pumpenbatterie, Reservoir, Loop-/Pumpenalter, normale und kritische Pumpenzustände.

**Ergebnis:** fachliche AAPS-/Pumpenanzeige einschließlich 0-vs-fehlend und Reservoir 0 U.

### Stufe 6: Treatments und Komponentenalter

**Inhalt:** initial 50 Treatments, lokale Maximumsuche, Pagination für fehlende SA/CA/RA, aktive Temp-Basal-Auswahl.

**Ergebnis:** SA/CA/RA und Basalregel vollständig; keine künstliche Ereignis-Altersgrenze.

### Stufe 7: Vereinfachte Diagnosekette

**Inhalt:** drei technische Verbindungen, zwei Datenzustände, ERROR/WARNING/OLD/OK/UNKNOWN, Abbruchregeln, Symbolgrammatik.

**Ergebnis:** Uhr zeigt Handlungsbedarf und groben Ort, ohne Scheingenauigkeit.

### Stufe 8: Always-on, vollständige Tests und Release

**Inhalt:** Gruppenoffset, Farben, Speicherprüfung, sämtliche Unit-Tests, Simulator-Abnahmematrix, README und Releasebuild.

**Ergebnis:** reproduzierbares Releasepaket für Installation und weitere Repositoryarbeit.

## 7. Qualitätsgates

Jede Stufe endet mit den für sie vorgesehenen Produktionsbuild-, Test- und Simulatornachweisen. Stufe 0 benötigt mindestens erfolgreichen Projektbuild und zwingende Simulatorabnahme auf `vivoactive5`; spätere Stufen verwenden zusätzlich ihre Unit-Tests. Die nächste Stufe startet erst nach erfolgreicher Abnahme. Keine neue Produktionsdatei oder Architektur ohne Entscheidung.

### Verbindliche Build- und Simulatorregeln

- Die erste Kompilierung erfolgt erst, wenn App, View, Manifest, Jungle und erforderliche Ressourcen einen coherent buildbaren Projektstand bilden. Absichtlich unvollständige Zwischensätze werden nicht kompiliert.
- Danach wird nach jeder materiellen Monkey-C-Änderung kompiliert.
- Die Simulatorvalidierung auf `vivoactive5` ist für die Akzeptanz von Stufe 0 zwingend.
- Wenn der Agent den Simulator nicht starten kann, bleibt Stufe 0 gesperrt, bis Michael die manuelle Prüfung durchgeführt hat.
- Ein erfolgreicher Build ist nicht die vollständige Stufe-0-Abnahme.
- Besteht bereits ein Manifest, wird seine UUID unverändert übernommen; eine neue UUID wird nur einmal erzeugt, wenn kein Manifest existiert.

### Stufe-0-Dateien und Implementierungsgrenzen

- `manifest.xml`
- `monkey.jungle`
- `source/NightscoutWatchFaceApp.mc`
- `source/NightscoutWatchFaceView.mc`
- ausschließlich für Manifest oder Ressourcencompiler strikt erforderliche Ressourcen
- `.gitignore`, falls nötig oder unvollständig
- Keine XML-Layout-Ressource.

Monkey-C-Code muss idiomatisch sein und dokumentierte `Toybox`-APIs verwenden. JavaScript, TypeScript, Java, Kotlin und C# enthalten Konstrukte, die in Monkey C nicht existieren und dürfen nicht verwendet werden. Compiler- und Simulatorergebnisse sind autoritativ.


## Verbindliche lokale Toolchain

- Installierte und verbindliche SDK-Version: **Garmin Connect IQ SDK 9.3.0**.
- Zielprodukt: **`vivoactive5`**.
- Laufzeit: **OpenJDK 21**.
- Minimales Connect IQ API-Level: **5.1.0**.
- Ein automatischer Wechsel auf eine andere SDK-Version ist für Coding-Agent und Buildskripte untersagt.
