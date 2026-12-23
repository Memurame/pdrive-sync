[← Dokumentation](README.md)

# Arch Linux

## 1. Paket installieren

Fertige Pakete (nur x86_64) liegen im Pacman-Repo [arch-repo](https://github.com/Memurame/arch-repo). Einmalig ans Ende von
`/etc/pacman.conf` eintragen (die Pakete sind nicht signiert):

```ini
[memurame]
SigLevel = Optional TrustAll
Server = https://github.com/Memurame/arch-repo/releases/download/repo
```

Dann installieren:

```sh
sudo pacman -Syu pdrive-sync
```

Ohne Repo-Eintrag geht es auch: Das Paket hängt an jedem [Release](https://github.com/Memurame/pdrive-sync-nixos/releases) ab 0.7.3
und lässt sich mit `sudo pacman -U <Link>` installieren.

Oder selbst bauen (braucht `base-devel` und `git`, Bun lädt der Build selbst):

```sh
git clone https://github.com/Memurame/pdrive-sync-nixos.git
cd pdrive-sync-nixos/packaging/arch
makepkg -si
```

## 2. Schlüsselbund einrichten

Die Anmeldung wird im **Secret Service** gespeichert. GNOME, KDE Plasma und KeePassXC (mit aktivierter Secret-Service-Integration)
bringen einen mit. Prüfen, ob schon einer da ist:

```sh
busctl --user list --activatable | grep org.freedesktop.secrets
```

Kommt keine Ausgabe (typisch bei niri, Hyprland oder Sway), `gnome-keyring` installieren:

```sh
sudo pacman -S --needed gnome-keyring
```

Damit er sich beim Anmelden selbst entsperrt, gehören zwei Zeilen in die PAM-Datei des Login-Managers. Bei greetd ist das
`/etc/pam.d/greetd`: die erste nach der letzten `auth`-Zeile, die zweite ans Ende:

```text
auth       optional     pam_gnome_keyring.so
session    optional     pam_gnome_keyring.so auto_start
```

Danach einmal ab- und wieder anmelden. Bei automatischem Login ohne Passwort bleibt der Schlüsselbund gesperrt und fragt nach.

Alternative ohne Schlüsselbund ist ein eingerichtetes [`pass`](https://www.passwordstore.org/):
`pdrive-sync config set credentialsStore pass`.

## 3. Anmelden und starten

```sh
pdrive-sync login                                      # Anmeldung im Browser
pdrive-sync folder add Dokumente ~/Dokumente /Dokumente
pdrive-sync sync -n                                    # Probelauf, ändert nichts
systemctl --user enable --now pdrive-sync
pdrive-sync status
```

Weitere Einstellungen: `pdrive-sync config set …` (siehe [Befehle](befehle.md)).

## Aktualisieren und entfernen

- **Aus dem Pacman-Repo:** `sudo pacman -Syu`. Neue Releases erscheinen dort spätestens nach einem Tag.
- **Mit `pacman -U` installiert:** den Befehl mit dem Link der neuen Version wiederholen.
- **Selbst gebaut:** `git pull` und wieder `makepkg -si`.
- **Danach** den Agenten neu starten: `systemctl --user restart pdrive-sync`.
- **Entfernen:** `systemctl --user disable --now pdrive-sync`, dann `sudo pacman -R pdrive-sync`. Konfiguration und Stand bleiben im Home liegen.
