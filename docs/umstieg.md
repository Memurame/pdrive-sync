[← Dokumentation](README.md)

# Umstieg von älteren Versionen

## Umstieg von 0.6 (Umbenennung in pdrive-sync)

Ab 0.7 heißen Programm, Dienst und Option **pdrive-sync**, ebenso das Repo (ohne Proton-Marke im Namen, bis 0.7.3 `pdrive-sync-nixos`).

- **Flake:** `url = "github:Memurame/pdrive-sync";`. Die alten Repo-Adressen leitet GitHub weiter.
- **Home Manager:** `services.proton-drive-sync` funktioniert weiter. Home Manager weist auf den neuen Namen `services.pdrive-sync` hin.
- **Programm:** `pdrive-sync` statt `proton-drive-sync`. Der Dienst heißt jetzt `pdrive-sync.service`.
- **Automatische Übernahme beim ersten Start:** Verzeichnisse (`~/.local/state`, `~/.local/share`, `~/.cache`), eine selbst angelegte
  Config und die Anmeldung (Schlüsselbund bzw. `pass`) werden übernommen. Ein neues `login` ist nicht nötig.

## Umstieg von 0.5 (Python)

- **Config:** Die bestehende `config.json` wird weiter gelesen. Veraltete Schlüssel (`remotePoll`, `trayIcon`, `protonBin`) werden ignoriert.
- **Home Manager:** Die Optionen `remotePoll`, `trayIcon` und `protonPackage` sind entfernt. Home Manager meldet sie mit einem Hinweis.
- **Stand:** Der alte Sync-Stand wird nicht übernommen. Der erste Lauf vergleicht per Prüfsumme und überträgt nichts doppelt.
- **Anmeldung:** einmal neu mit `pdrive-sync login`.
- **Oberfläche:** Die grafische Oberfläche (Einstellungsfenster, Übersicht, Taskleisten-Symbol) entfällt. Ersatz sind `status`, `log`,
  `folder` und `config`.
