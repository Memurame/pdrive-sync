[← Dokumentation](README.md)

# Entwicklung

```sh
nix build                                       # Paket bauen (Arch: cd packaging/arch && makepkg)
./result/bin/pdrive-sync --config test.json sync -n
```

Gebaut wird im Quellbaum des offiziellen CLI (`ProtonDriveApps/sdk`, in nixpkgs als `proton-drive-cli`). Dessen Initialisierung
(Anmeldung, HTTP, Verschlüsselung, Cache) wird wiederverwendet, mit eigener App-Kennung, eigenen Verzeichnissen und eigenem
Sitzungsspeicher. Unser Code liegt in `src/` und landet beim Build in `cli/src/sync/`:

- `main.ts`: Befehle
- `agent.ts`: Agent (inotify, Drive-Events, Zeitsteuerung)
- `syncer.ts`: Abgleich (Planen, Hoch- und Herunterladen, Konflikte, Checkpoints)
- `remote.ts`: Zugriff auf Proton Drive über das SDK
- `local.ts`: lokaler Scan, Ausnahmen, Prüfsummen
- `state.ts`: Stand, Event-IDs, Status, Änderungsprotokoll
- `settings.ts`: Konfiguration

## Verpackung

- `VERSION`: Versionsnummer für alle Pakete. Der Release-Tag muss `v<VERSION>` heißen
- `scripts/patch-sdk.sh`, `scripts/build.sh`: SDK-Quellbaum anpassen und bauen, gemeinsam für Nix und Arch
- `package.nix`, `flake.nix`, `hm-module.nix`: Nix und Home Manager
- `packaging/arch/PKGBUILD`: Arch-Paket, baut aus dem Repo-Checkout, mit fest gehashtem SDK und Bun
- `packaging/pdrive-sync.service`: systemd-User-Dienst für die Pakete außerhalb von Nix
- `.github/workflows/release.yml`: baut bei jedem GitHub-Release das Arch-Paket und hängt es an. [arch-repo](https://github.com/Memurame/arch-repo) holt es dort täglich ab,
  sofort mit `gh workflow run update.yml --repo Memurame/arch-repo`

## Neues Release

1. `VERSION` erhöhen, auf `dev` committen und nach `main` übernehmen.
2. Release anlegen: `gh release create v<VERSION> --target main --title "v<VERSION> – Kurzbeschreibung" --generate-notes`
3. Warten, bis der Workflow das Arch-Paket angehängt hat (`gh run watch`).
4. `gh workflow run update.yml --repo Memurame/arch-repo`, sonst holt es der nächste tägliche Lauf.

Pakete nie unter derselben Version ersetzen, sonst bietet Pacman sie nicht als Update an.
