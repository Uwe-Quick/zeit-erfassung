# Zeit-Erfassung

Native iPhone-App (SwiftUI + SwiftData) zur Erfassung von Arbeitszeiten nach Projekten/Kunden mit monatlichem CSV-Report-Export.

## Features (MVP)

- **Projekte/Kunden:** Anlegen, Bearbeiten, Archivieren – mit Kunde, Stundensatz und Farbe
- **Zeiterfassung:** Live-Timer (Start/Stopp) und manuelle Nacherfassung
- **Reports:** Monatsauswertung mit Stunden und Beträgen pro Projekt
- **Export:** CSV-Tabelle (Semikolon-getrennt, Excel-kompatibel) über das iOS-Share-Sheet
- **Datenspeicherung:** ausschließlich lokal auf dem Gerät (SwiftData), kein Server, kein Account

## Voraussetzungen

- Mac mit Xcode 15 oder neuer
- iOS-17-fähiges iPhone oder Simulator
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) zum Generieren des Xcode-Projekts:
  ```bash
  brew install xcodegen
  ```

## Projekt bauen

```bash
xcodegen generate
open ZeitErfassung.xcodeproj
```

In Xcode unter **Signing & Capabilities** das eigene Developer-Team auswählen, dann auf iPhone oder Simulator starten.

> Das Xcode-Projekt wird von `project.yml` generiert und ist bewusst nicht eingecheckt.

## Projektstruktur

```
ZeitErfassung/
├── ZeitErfassungApp.swift      # App-Einstieg, SwiftData-Container
├── Models/                     # Project und TimeEntry (SwiftData)
├── Views/                      # Tab-Views: Erfassen, Projekte, Reports
├── Services/CSVExporter.swift  # CSV-Generierung (Excel-kompatibel)
├── Utilities/                  # Formatierer (de_DE) und Farben
└── Resources/Assets.xcassets   # App-Icon (1024x1024-Bild hier ergänzen)
```

## CSV-Export

Der Monatsreport wird als UTF-8-CSV mit Semikolon als Trennzeichen und Komma als Dezimaltrennzeichen exportiert (direkt in deutscher Excel-Version öffnbar). Enthalten sind alle Einträge des Monats sowie eine Zusammenfassung pro Projekt mit Gesamtstunden und -betrag.
