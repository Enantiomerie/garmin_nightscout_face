# Nightscout Watchface: Arbeitsabfolge für Michael v2

1. **Festlegungen freigeben:** Prüfe insbesondere die vereinfachte Diagnosekette in Nightscout_Watchface_Pflichtenheft_und_Abnahmekriterien_v21.md, Kapitel 9.
2. **Nightscout-Zugang vorbereiten:** Lege in Nightscout einen eigenen Subject Access Token mit ausschließlich lesbarer Rolle an. Token nicht in Dokumente, Git oder Agentenprompts kopieren.
3. **Toolchain installieren:** Garmin Connect IQ SDK 9.3.0 über SDK Manager, Garmin Connect IQ Extension für VS Code und Java 17 LTS installieren.
4. **Developer Key erzeugen:** In VS Code über die Connect-IQ-Befehle erzeugen und den Pfad lokal als `CIQ_DEVELOPER_KEY` setzen.
5. **Neues Repository anlegen:** Leeres Git-Repository erstellen; Nightscout_Watchface_Pflichtenheft_und_Abnahmekriterien_v21.md, Nightscout_Watchface_Architektur_und_Umsetzungskonzept_v23.md und Nightscout_Watchface_Repository_Bauplan_fuer_Coding_Agent_v5.md unter `docs/` ablegen.
6. **Coding-Agent nur mit Stufe 0 beauftragen:** Noch keinen vollständigen Projektbau verlangen. Nach jeder Stufe Build- und Testergebnis kontrollieren.
7. **Simulator prüfen:** Zielgerät exakt `vivoactive5`; Watchface muss in jeder Stufe im Garmin-Simulator starten.
8. **Nightscout-Origin und Token lokal eintragen:** Erst ab Stufe 3. Keine echten Credentials in Fixtures verwenden.
9. **Jede Stufe abnehmen:** Checkliste aus `Nightscout_Watchface_Entwicklungsstufen_und_Quality_Gates_v2.md` abhaken; erst danach nächste Stufe starten.
10. **Integrationstest durchführen:** Prüfe reale Eventtypen für Sensor-, Kanülen- und Reservoirwechsel sowie tatsächliche AndroidAPS-DeviceStatus-Felder deiner Nightscout-Instanz.
11. **Visuelle Abnahme:** Normal, OLD, WARNING, ERROR, kritische Pumpe, rote Uhrzeit, mmol/L und alle vier Always-on-Positionen im Simulator prüfen.
12. **Erst danach Releasebuild:** PRG erzeugen, Speicherlimit prüfen, Version taggen und auf der vívoactive 5 testen.
