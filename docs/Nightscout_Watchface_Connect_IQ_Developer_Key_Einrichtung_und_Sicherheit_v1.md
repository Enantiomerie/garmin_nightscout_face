# Nightscout Watchface: Connect-IQ-Developer-Key einrichten und schützen v1

## Zweck

Der Developer Key signiert lokale Connect-IQ-Builds. Der Developer Key ist unabhängig vom Nightscout-Token und darf weder in Git noch in Coding-Agent-Prompts gelangen.

## Empfohlener Speicherort unter Linux

`$HOME/.config/garmin-connectiq/developer_key.der`

Dateirechte:

`chmod 600 "$HOME/.config/garmin-connectiq/developer_key.der"`

## Erzeugung in VS Code

1. Garmin Connect IQ Extension installieren.
2. Befehlspalette öffnen.
3. `Monkey C: Generate a Developer Key` ausführen.
4. Den dauerhaften Speicherort außerhalb des Repositorys wählen.
5. Den Key verschlüsselt sichern.

## Umgebungsvariable

In `~/.bashrc`:

`export CIQ_DEVELOPER_KEY="$HOME/.config/garmin-connectiq/developer_key.der"`

Danach:

`source ~/.bashrc`

Prüfung:

`test -f "$CIQ_DEVELOPER_KEY" && echo "Developer Key gefunden"`

## Buildverwendung

`monkeyc -f monkey.jungle -d vivoactive5 -o bin/NightscoutWatchFace.prg -y "$CIQ_DEVELOPER_KEY" -l 3 -O2`

## Repositoryschutz

In `.gitignore`:

`*.der`

`*.pem`

`*.key`

`developer_key*`

`bin/`

## Coding-Agent-Regel

Der Coding-Agent erhält nur die Information, dass der Pfad über `CIQ_DEVELOPER_KEY` bereitsteht. Der Agent darf den Schlüssel nicht lesen, ausgeben, kopieren oder in das Repository aufnehmen.

## Sicherung

Den Key mindestens einmal verschlüsselt sichern. Bei Verlust kann ein neuer Key für neue lokale Builds erzeugt werden; für konsistente Signatur- und Veröffentlichungsabläufe sollte derselbe geschützte Key dauerhaft verwendet werden.
