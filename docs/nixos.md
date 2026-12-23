[← Dokumentation](README.md)

# NixOS (Flake + Home Manager)

## Installieren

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

Nach `nixos-rebuild switch` einmal anmelden und Ordner hinzufügen:

```sh
pdrive-sync login                                      # Anmeldung im Browser
pdrive-sync folder add Dokumente ~/Dokumente /Dokumente
pdrive-sync status
pdrive-sync log -f                                     # Änderungen live verfolgen
```

`folder add` und `login` starten den Agenten (systemd-User-Dienst `pdrive-sync`) automatisch neu.

## Ordner deklarativ in Nix

```nix
services.pdrive-sync = {
  enable = true;
  debounce = 5;          # Sekunden Ruhe nach einer lokalen Änderung
  fullScanHours = 24;    # vollständiger Abgleich (dazwischen Drive-Events)
  maxDeletes = 50;       # Sicherheitsgrenze pro Lauf
  exclude = [ ".git" "node_modules" ];
  # credentialsStore = "pass";   # Standard: "keychain" (Secret Service)
  folders = {
    Dokumente = { local = "~/Dokumente"; remote = "/Dokumente"; };
    Alles     = { local = "~/ProtonDrive"; remote = "/"; };      # "/" = ganzes Drive
  };
};
```

Sind `folders` gesetzt, verwaltet Home Manager die Konfiguration. `folder add` und `config set` verweisen dann auf `home.nix`.

## Voraussetzungen

- **Sitzungsspeicher:** Die Sitzung liegt im **Secret Service** (GNOME Keyring, KWallet, …) oder in [`pass`](https://www.passwordstore.org/).
  Der Speicher muss entsperrt sein, solange der Agent läuft. Unter Fenstermanagern wie Hyprland oder Sway z. B.
  `services.gnome-keyring.enable = true;` setzen.
- **Eigene Sitzung:** Die Sitzung ist unabhängig vom offiziellen `proton-drive` CLI, nötig ist ein eigenes `pdrive-sync login`.
