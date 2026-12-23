# pdrive-sync

Zwei-Wege-Sync zwischen lokalen Ordnern und [Proton Drive](https://proton.me/drive).
Ein Hintergrund-Agent überwacht deine Ordner und gleicht Änderungen in beide Richtungen ab. Bedient wird er komplett über die Kommandozeile.

Geschrieben in TypeScript für [Bun](https://bun.sh), direkt auf Protons offiziellem
[Drive-SDK](https://github.com/ProtonDriveApps/sdk) (MIT).

> **Drittanbieter-Programm:** nicht offiziell von Proton unterstützt. Es meldet sich gegenüber Proton ehrlich als
> `external-drive-pdrive_sync@<version>` an.
>
> **Status:** experimentell. Das Drive-SDK ist noch vor Version 1.0. Lege vor dem ersten Sync wichtiger Daten ein Backup an.

## Verfügbar für

| System | Architektur | Installation |
|---|---|---|
| NixOS (Home Manager) | x86_64, aarch64 | Flake |
| Arch Linux | x86_64 | Pacman-Repo |

## Installation unter NixOS

```nix
# flake.nix deiner NixOS-Konfiguration
inputs.pdrive-sync = {
  url = "github:Memurame/pdrive-sync-nixos";
  inputs.nixpkgs.follows = "nixpkgs";
};

# im home-manager-Teil:
home-manager.sharedModules = [ pdrive-sync.homeManagerModules.default ];
```

```nix
# home.nix
services.pdrive-sync.enable = true;
```

Danach `nixos-rebuild switch` ausführen. Mehr dazu: [NixOS-Anleitung](docs/nixos.md).

## Installation unter Arch Linux

Einmalig ans Ende von `/etc/pacman.conf` eintragen (die Pakete sind nicht signiert):

```ini
[memurame]
SigLevel = Optional TrustAll
Server = https://github.com/Memurame/arch-repo/releases/download/repo
```

Dann installieren:

```sh
sudo pacman -Syu pdrive-sync
```

Mehr dazu, auch zum Selbstbauen: [Arch-Anleitung](docs/arch.md).

## Erste Schritte

Die Anmeldung braucht einen Schlüsselbund (Secret Service, z. B. GNOME Keyring oder KWallet) oder `pass`. Einrichtung:
[NixOS](docs/nixos.md#voraussetzungen), [Arch Linux](docs/arch.md#2-schlüsselbund-einrichten).

```sh
pdrive-sync login                                      # Anmeldung im Browser
pdrive-sync folder add Dokumente ~/Dokumente /Dokumente
pdrive-sync status
```

Unter Arch den Agenten noch einschalten: `systemctl --user enable --now pdrive-sync`.

## Dokumentation

Funktionsweise, alle Befehle, Umstieg und Entwicklung: [docs/](docs/README.md)

## Lizenz

[MIT](LICENSE). Dieses Projekt ist kein offizielles Produkt von Proton AG.
