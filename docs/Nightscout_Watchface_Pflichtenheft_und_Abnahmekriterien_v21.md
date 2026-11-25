# Nightscout Watchface: Pflichtenheft und Abnahmekriterien v21

## 1. Ziel und Plattform

Nightscout-Watchface für Garmin vívoactive 5, 390 × 390 Pixel AMOLED. Implementierung in Monkey C mit Garmin Connect IQ SDK 9.3.0, minimalem Connect IQ API-Level 5.1.0 und OpenJDK 21. Das Zielprodukt ist `vivoactive5`.

## 2. Abruf und Authentifizierung

- Ausschließlich Nightscout API v3.
- Fester Abrufzyklus: 60 Sekunden.
- `maybeStartFetch(nowEpoch)` startet nur bei gültiger Konfiguration, ohne aktiven Zyklus und nach mindestens 60 Sekunden.
- JWT-Austausch: `GET /api/v2/authorization/request/{urlEncodedAccessToken}`.
- Nur Read-only Subject Access Token; kein API-Secret-, Admin-, API-v1- oder URL-Token-Fallback.
- API-v3-Aufrufe mit `Authorization: Bearer <JWT>` und `Accept: application/json`.
- JWT nur im RAM und pro Zyklus neu.
- JWT und alle Requests teilen ein Gesamtbudget von 20 Sekunden.
- Späte Callbacks einer alten `cycleId` werden ignoriert.

## 3. API-v3-Abfragen

### Entries

- Endpoint: `/api/v3/entries`
- `limit=50`, `sort$desc=date`
- Zeitraum: konfigurierte Historie plus 10 Minuten Sicherheitsreserve
- Felder: `date,sgv,direction,type,isValid,created_at,srvModified,identifier`
- Lokal sortieren, identische Duplikate zusammenführen.

### DeviceStatus

- Endpoint: `/api/v3/devicestatus`
- `limit=1`, `sort$desc=created_at`
- Felder: `created_at,date,uploader,device,openaps,pump,loop,iob,cob,battery,identifier`
- Nur aktueller Zustand; kein Rückgriff auf ältere Zustände.

### Profile

- Endpoint: `/api/v3/profile`
- `limit=1`, `sort$desc=created_at`
- Felder: `created_at,startDate,defaultProfile,store,units,identifier`
- Nur aktuelles Profil; keine Profilhistorie.

### Treatments

- Endpoint: `/api/v3/treatments`
- initial `limit=50`, `skip=0`, `sort$desc=created_at`
- Felder: `eventType,date,created_at,isValid,percent,duration,enteredBy,notes,identifier`
- `isValid=false` ignorieren; lokale Maximumsuche.
- Für noch fehlende SA/CA/RA-Ereignisse mit `skip=50,100,...` fortsetzen, bis gefunden oder Seite kürzer als 50.
- Keine künstliche zeitliche Maximalgrenze.

## 4. CGM

- Einheiten Auto, mg/dL und mmol/L.
- Interne Speicherung: ganzzahlig mg/dL.
- Anzeige mmol/L: `mg/dL / 18.0`, kaufmännisch auf eine Nachkommastelle.
- Grenzwert mmol/L: `round(value * 18.0)` in mg/dL normalisieren.
- Auto verwendet die Einheit des aktuellen Profils; fehlt sie, mg/dL und technische Warnung.
- Low und High: darunter rot, dazwischen blau, darüber rot.
- Verlauf aus Punkten ohne Verbindungslinie; Grenzlinien schaltbar; 30/60/90/120 Minuten.
- Altersgrenze Standard 15 Minuten.
- Über Altersgrenze: `OLD`, letzter Wert sichtbar, durchgestrichen, Uhr-Overlay.
- Jeder numerische SGV eines `type=sgv`-Entries wird unabhängig von seiner Höhe angezeigt. Keine medizinische Min-/Max-Validierung.
- Zahlen und numerische Strings werden akzeptiert.
- Nicht darstellbar: kein SGV-Entry, fehlender/nichtnumerischer SGV, unbrauchbarer Zeitstempel, `isValid=false` oder nicht verarbeitbare Antwortstruktur.
- Dann bleibt der letzte RAM-Wert durchgestrichen mit Fehler-/Frageoverlay sichtbar. Nach Neustart ohne RAM-Wert bleibt das CGM-Feld leer mit Overlay.

## 5. Basal, IOB und COB

- Aktives Temp-Basal: `basalPercent = 100 + treatment.percent`.
- Aktiv: `start <= now < start + duration`; bei mehreren gewinnt die neueste Startzeit.
- Beispiele: `-30 -> 70 %`, `0 -> 100 %`, `150 -> 250 %`.
- Kein aktives Temp-Basal bei verwertbaren Treatments: bekannte 100 %.
- Treatments technisch nicht verwertbar: grauer Strich.
- Keine U/h, keine Restdauer, keine Begrenzung oberhalb 200 %.
- IOB und COB separat schaltbar. `0` ist gültig; fehlend ist unbekannt. Deaktivierte Anzeigen sind nicht sichtbar.

## 6. Komponentenalter

- SA: letztes Sensor-Start-Treatment.
- CA: letztes Site-Change-Treatment.
- RA: letztes Insulin-/Reservoirwechsel-Treatment.
- Ereigniszeit `date`, ersatzweise `created_at`.
- Das letzte vorhandene Ereignis bleibt Basis; nur ohne jemals vorhandenes Ereignis `UNKNOWN`.
- SA/CA/RA separat, außerhalb der Diagnosekette, nach Schwellenüberschreitung rot invertiert.

## 7. Batterien und Reservoir

### Batterien

- unbekannt/nicht numerisch: graues Batteriesymbol ohne Zahl
- `<=0`: leer
- `1..25`: Viertel
- `26..50`: Halb
- `51..75`: Dreiviertel
- `76..100`: Voll
- Unter konfiguriertem Grenzwert exakte Prozentzahl rot invertiert; gleich Grenzwert noch keine Unterschreitung.
- Pumpenspannung ignorieren. Deaktivierte Anzeigen vollständig ausblenden.

### Reservoir

- fehlend/nicht numerisch/negativ: unbekannt, graues Symbol
- `0 U`: kritische Pumpenansicht, auch bei deaktivierter normaler Reservoiranzeige
- `1 U` bis einschließlich Grenzwert: Warnung und Zahl rot invertiert
- oberhalb Grenzwert: normal
- Standardgrenzwert 20 U

## 8. Pumpe

Normale Warnungen: Status OLD, Akku niedrig, Reservoir niedrig, RA überschritten, Suspendierung ohne kritischen Alarm.

Kritisch: Okklusion/Abgabeblockade, Reservoir 0 U, unerwarteter Stopp, strukturierter kritischer Alarm. Kritische Ansicht entfernt den Verlauf; aktueller CGM-Wert und Alter bleiben klein sichtbar.

## 9. Vereinfachte Diagnosekette

### 9.1 Sichtbare Struktur

```text
Watch -> Phone -> Nightscout -> Source
                              |-> CGM
                              `-> Pumpe
```

`Datenquelle` fasst den nicht zuverlässig trennbaren vorgelagerten Weg zusammen:

```text
CGM-Sensor -> Lese-App -> AAPS -> Nightscout
Pumpe -> AAPS -> Nightscout
```

Die Uhr behauptet keine feinere Fehlerlokalisierung.

### 9.2 Zustände

- `ERROR`: Verbindung oder nutzbare Daten fehlen; rotes Kreuz beziehungsweise kritisches Symbol.
- `WARNING`: Daten unvollständig oder fachlicher Warnzustand; Warnsymbol.
- `OLD`: Daten vorhanden, aber älter als konfigurierte Grenze; Uhr-Overlay.
- `OK`: in Ordnung; Kette bleibt unsichtbar.
- `UNKNOWN`: noch nicht bewertbar; grauer Strich nur, wenn die Kette wegen eines anderen Problems sichtbar ist.
- `PENDING`: nur intern; niemals als Warnkette anzeigen.

Priorität: `ERROR > WARNING > OLD > OK > UNKNOWN`. `PENDING` nimmt nicht an der sichtbaren Priorisierung teil.

### 9.3 Technische Verbindungen

#### `watchToPhone`

| Status | Meldung |
|---|---|
| OK | Telefon erreichbar |
| ERROR | Telefonverbindung prüfen |
| UNKNOWN | Telefonstatus unbekannt |

WARNING und OLD werden hier nicht verwendet.

#### `phoneToNightscout`

| Status | Meldung |
|---|---|
| OK | Nightscout erreichbar |
| WARNING | Nightscout nur teilweise erreichbar |
| ERROR | Nightscout, Internet, URL oder Zugangsdaten prüfen |
| UNKNOWN | Nightscout-Status unbekannt |

OLD wird hier nicht verwendet.

#### `nightscoutToSource`

| Status | Meldung |
|---|---|
| OK | Datenquelle aktuell |
| OLD | Datenquelle liefert keinen aktuellen Stand |
| WARNING | Datenquelle liefert unvollständige Daten |
| ERROR | Datenquelle oder Synchronisierung prüfen |
| UNKNOWN | Datenquelle unbekannt |

### 9.4 Datenzustände

#### `cgmDataState`

| Situation | Status | Anzeige |
|---|---|---|
| aktueller numerischer SGV | OK | normal |
| SGV älter als Altersgrenze | OLD | durchgestrichen plus Uhr |
| kein neuer SGV, RAM-Wert vorhanden | WARNING | RAM-Wert durchgestrichen plus Fehler-/Frageoverlay |
| kein SGV und kein RAM-Wert | ERROR | kein Wert, Fehleroverlay |
| noch keine Entries-Antwort | UNKNOWN | nur bei sichtbarer Diagnose grau |

#### `pumpDataState`

| Situation | Status | Anzeige |
|---|---|---|
| aktuelle Pumpendaten ohne Warnung | OK | normal |
| Pumpendaten älter als Altersgrenze | OLD | Pumpensymbol mit Uhr |
| Akku/Reservoir niedrig, RA überschritten oder Suspendierung | WARNING | entsprechendes Warnsymbol |
| kritischer Alarm, Blockade, Stopp oder 0 U | ERROR | kritische Pumpenansicht |
| nicht bewertbar | UNKNOWN | graues Pumpensymbol bei sichtbarer Diagnose |

### 9.5 Ableitung und Sichtbarkeit

- `nightscoutToSource` wird aus aktiv bewerteten CGM- und Pumpendaten abgeleitet.
- Kritische Pumpe ergibt immer ERROR.
- CGM hat Vorrang als Hauptfunktion; mehrere aktive Zustände werden trotzdem an den Datenindikatoren gezeigt.
- Deaktivierte normale Anzeigen nehmen nicht an der Darstellung teil. Sicherheitskritische Pumpenzustände bleiben aktiv.
- Diagnosekette nur bei ERROR, WARNING oder OLD.
- Darstellung endet nach erstem sicher erkannten technischen ERROR.
- Bei Telefonfehler: `Uhr -X- Telefon`.
- Bei Nightscout-Fehler: `Uhr - Telefon -X- Nightscout`.
- Bei Datenproblem: Kette bis Datenquelle, daneben CGM-/Pumpenindikator.
- Lange Meldungen dienen Tests und Debug; Watchface zeigt Symbole.

## 10. Symbolgrammatik und Always-on

- Rot bedeutet Handlungsbedarf; Farbe ist nie einziges Merkmal.
- Uhr-Overlay: OLD.
- Kreuz auf Verbindung: ERROR.
- Großes Symbol plus Ausrufezeichen: kritisch.
- Grauer Strich: UNKNOWN.
- Main und Always-on verwenden denselben Uhrzeitfarbton; Always-on darf dunkler sein.
- Alle Elemente wechseln als Gruppe zwischen `(-2,-2)`, `(2,-2)`, `(2,2)`, `(-2,2)`.
- Positionswechsel höchstens einmal pro Minute; keine kontinuierliche Animation.

## 11. Architektur, Toolchain und Tests

Produktionsdateien werden stufenweise ergänzt: `NightscoutWatchFaceApp.mc`, `NightscoutWatchFaceView.mc`, `NightscoutClient.mc`, `RequestCoordinator.mc`, `WatchData.mc`, `DataEvaluator.mc`, `MainRenderer.mc`, `SettingsRepository.mc`.

### Verbindliche Toolchain und Abnahme

- Garmin Connect IQ SDK 9.3.0.
- OpenJDK 21.
- Zielprodukt: `vivoactive5`.
- Minimales Connect IQ API-Level: 5.1.0.
- Developer Key außerhalb des Repositorys.
- Die erste Kompilierung erfolgt erst, wenn App, View, Manifest, Jungle und die für den Manifest- beziehungsweise Ressourcencompiler benötigten Ressourcen einen zusammenhängend buildbaren Projektstand bilden. Ein absichtlich unvollständiger Zwischensatz von Dateien wird nicht kompiliert.
- Nach der ersten erfolgreichen Kompilierung wird nach jeder materiellen Monkey-C-Änderung kompiliert.
- Unit-Tests mit `Toybox.Test`; Simulatorprüfung auf `vivoactive5` ist für die Stufe-0-Abnahme verbindlich. Ein erfolgreicher Build allein erfüllt die Stufe-0-Abnahme nicht.
- Kann der Agent den Simulator nicht starten, bleibt Stufe 0 gesperrt, bis Michael die manuelle Prüfung durchgeführt hat.
- Die Kompilierungs- und Simulatorergebnisse sind maßgeblich.

### Stufe-0-Dateiumfang und Berechtigungen

- Stufe 0 deklariert keine App-Berechtigungen.
- `Communications` wird erst in Stufe 3 zusammen mit der ersten HTTP-Implementierung ergänzt.
- Stufe-0-Dateien: `manifest.xml`, `monkey.jungle`, `source/NightscoutWatchFaceApp.mc`, `source/NightscoutWatchFaceView.mc`, nur für Manifest oder Ressourcencompiler strikt benötigte Ressourcen sowie gegebenenfalls `.gitignore`.
- Kein XML-Layout-Ressource in Stufe 0; die Zeichenfläche wird direkt mit `Graphics.Dc` gezeichnet.
- Die Geräte-Einstellungen für 12/24 Stunden bestimmen die Uhrzeitdarstellung. Stunden und Minuten werden zweistellig gerendert, ohne AM/PM. Der normale Garmin Watch-Face-Lebenszyklus wird verwendet; in Stufe 0 wird kein Timer erstellt.

### Manifest und Monkey C

- Die Manifest-UUID wird einmalig erzeugt, wenn kein Manifest vorhanden ist. Besteht ein Manifest, bleibt seine UUID in allen späteren Änderungen erhalten und wird niemals im normalen Änderungsablauf neu erzeugt.
- Monkey-C-Implementierungen müssen idiomatisch sein und dokumentierte `Toybox`-APIs verwenden.
- JavaScript-, TypeScript-, Java-, Kotlin- oder C#-Konstrukte, die in Monkey C nicht existieren, sind ausdrücklich verboten.


## Verbindliche lokale Toolchain

- Installierte und verbindliche SDK-Version: **Garmin Connect IQ SDK 9.3.0**.
- Zielprodukt: **`vivoactive5`**.
- Laufzeit: **OpenJDK 21**.
- Minimales Connect IQ API-Level: **5.1.0**.
- Ein automatischer Wechsel auf eine andere SDK-Version ist für Coding-Agent und Buildskripte untersagt.
