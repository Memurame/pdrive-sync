[← Dokumentation](README.md)

# Funktionsweise

- **Lokal:** inotify meldet Änderungen. `debounce` Sekunden (Standard 5) nach der letzten Änderung wird abgeglichen.
- **Remote über Drive-Events, wie Proton es verlangt:** Das SDK fragt alle 30 s die Event-Liste ab. Der Agent liest danach nur die
  betroffenen Ordner neu und durchsucht nicht den ganzen Baum. Ein vollständiger Abgleich läuft beim ersten Start und alle
  `fullScanHours` Stunden (Standard 24).
- **Echter Zwei-Wege-Abgleich:** Jeder Lauf vergleicht lokal, remote und den Stand nach dem letzten Lauf.
- **Schneller Erstabgleich:** Liegen Dateien auf beiden Seiten, vergleicht der Agent sie per SHA-1-Prüfsumme, die Proton zu jeder
  Datei speichert. Nichts wird doppelt übertragen.
- **Eine Anmeldung pro Sitzung:** Der Agent meldet sich einmal an und hält die Verbindung. Er startet kein Programm pro Datei.
- **Sicherheitsnetz:** Löschungen landen im Proton-Papierkorb bzw. in einem lokalen Papierkorb. Ein Lösch-Limit pro Lauf verhindert
  Massenlöschungen, z. B. wenn ein Laufwerk nicht eingehängt ist.

## Was in welchem Fall passiert

| Situation | Aktion |
|---|---|
| nur lokal neu/geändert | Upload (bei Änderung als neue Revision) |
| nur remote neu/geändert | Download (mit Prüfsummen-Kontrolle) |
| beide Seiten geändert | **Konflikt:** Die lokale Version wird zu `name (Konflikt <host> <datum>).ext` und hochgeladen, die Remote-Version behält den Namen |
| lokal gelöscht | remote in den **Proton-Papierkorb** |
| remote gelöscht | lokal nach `~/.local/share/pdrive-sync/trash/<ordner>/<datum>/` |
| beim ersten Lauf auf beiden Seiten vorhanden | gleiche Prüfsumme → identisch, sonst Konflikt |
| Proton Docs / Sheets | werden ignoriert (nur online verfügbar) |
