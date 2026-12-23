[← Dokumentation](README.md)

# Befehle und Dateien

```text
pdrive-sync login | logout
pdrive-sync folder list
pdrive-sync folder add NAME LOKAL REMOTE [--exclude MUSTER]…
pdrive-sync folder remove NAME
pdrive-sync config [show] | config set SCHLÜSSEL WERT | config path
pdrive-sync sync [-n|--dry-run] [--force] [--folder NAME]…
pdrive-sync watch
pdrive-sync status
pdrive-sync log [-n ANZAHL] [-f]
pdrive-sync reset NAME
pdrive-sync version | help
```

Einstellbar mit `config set`: `debounce`, `fullScanHours`, `maxDeletes`, `exclude` (kommagetrennt), `credentialsStore`.

Läuft der Agent, stößt `sync` bei ihm einen vollständigen Abgleich an.

Temporäre Dateien (`*.part`, `*.tmp`, `*.swp`, `*~`, `.~lock.*#`, `~$*`, `.DS_Store`, `Thumbs.db`) werden immer ignoriert.

## Wo liegt was?

| Was | Ort |
|---|---|
| Konfiguration | `~/.config/pdrive-sync/config.json` |
| Stand pro Ordner, Event-Stand, Status | `~/.local/state/pdrive-sync/` |
| letzte Änderungen (`log`) | `~/.local/state/pdrive-sync/activity.jsonl` |
| Agent-Ausgabe | `journalctl --user -u pdrive-sync -f` |
| SDK-Log | `~/.local/state/pdrive-sync/proton-drive.log` |
| SDK-Cache / Client-ID | `~/.cache/pdrive-sync/`, `~/.local/share/pdrive-sync/` |
| lokaler Papierkorb | `~/.local/share/pdrive-sync/trash/` |
| Sitzung | Secret Service, Dienst `pdrive-sync` (bzw. `pass`) |
