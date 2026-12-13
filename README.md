# LEK-Bastler

Ein Desktop-Werkzeug zum Auswählen und Exportieren von Aufgaben aus Word-Dokumenten mit robuster Strukturübertragung, Vorlagenlogik und eigenständiger Windows-Auslieferung.

Der fachliche Schwerpunkt liegt auf der schnellen Erstellung von Lernerfolgskontrollen (LEKs) aus vorhandenen Aufgabensammlungen.

Der aktuelle Versionsstand wird über `src/build_version_info.txt` und die GitHub-Releases gepflegt.

**[Aktuelles Release herunterladen](https://github.com/GoroTech-Tools/LEK-Bastler/releases/latest)**

## ✨ Hauptfunktionen

- **Intelligente Aufgaben-Extraktion**: Erkennt "Überschrift 1" formatierte Aufgaben automatisch
- **Vollständige Strukturerhaltung**: Tabellen, Listen, Formatierungen bleiben komplett erhalten
- **Präzise Metadaten-Extraktion**: Schwierigkeit und Keywords aus vollständigem Aufgabeninhalt
- **Optimierte GUI-Darstellung**: Spaltenbreiten angepasst für bessere Lesbarkeit
- **Vorlagen-System**: Automatische LEK-Erstellung mit professionellen Deckblättern
- **Eigenständige Windows-EXE**: Ausführbare Datei ohne Python-Installation
- **Seitennummerierung**: Automatische "Seite/Gesamtseiten" Nummerierung ab Seite 2
- **Benutzerfreundliche GUI**: Intuitive Bedienung mit korrekter Aufgabenvorschau und Metadaten

## 🚀 Schnellstart

### Option 1: Windows-Release (Empfohlen)

1. Laden Sie `LEK-Bastler_<Version>.zip` vom [aktuellen Release](https://github.com/GoroTech-Tools/LEK-Bastler/releases/latest) herunter
2. Entpacken Sie das Archiv
3. Führen Sie `LEK-Bastler_<Version>.exe` aus

Für die optionale KI-Bearbeitung gibt es zusätzlich `LEK-Bastler_<Version>_KI-Setup.zip`. Das Setup installiert
die Anwendung für den aktuellen Windows-Benutzer und lädt Ollama sowie Qwen3 4B herunter; dafür werden Internet
und mehrere Gigabyte freier Speicherplatz benötigt.

### Option 2: Python-Version

1. Python 3.13+ installieren
2. Virtuelle Umgebung und Abhängigkeiten installieren:

   ```powershell
   .\src\setup.ps1
   ```

3. Programm starten:

   ```powershell
   python src/main.py
   ```

## 🎯 Typischer Ablauf

1. Aufgabensammlung laden
2. Aufgaben sichten und filtern
3. Geeignete Aufgaben auswählen und freigeben
4. Optional die Gesamtausgabe prüfen
5. Export in `data/LEKs/` starten
6. Generierte LEK vor Veröffentlichung auf ungünstige Seitenumbrüche prüfen und bei Bedarf manuell nachbearbeiten

![Anwenderablauf LEK-Bastler](docs/diagramme/anwender_ablauf.svg)

## 📋 Verwendung

1. **Word-Datei laden**: Klicken Sie auf **Datei wählen & laden...** und wählen Sie Ihre Aufgabensammlung
2. **Aufgaben auswählen und freigeben**: Markieren Sie Aufgaben und klicken Sie auf **Auswahl freigeben**
3. **Optional Vorschau prüfen**: Öffnen Sie **Gesamtausgabe prüfen**
4. **Exportieren**: Klicken Sie auf **Freigaben exportieren** oder **Auswahl exportieren**
5. **Ergebnis prüfen**: Kontrollieren Sie die erzeugte LEK vor Veröffentlichung auf ungünstige Seitenumbrüche und überarbeiten Sie diese bei Bedarf manuell in Word

## 🗂️ Projektstruktur

```text
LEK-Bastler/
├── src/
│   ├── main.py             # Hauptprogramm mit GUI
│   ├── word_processor.py   # Word-Dokumentverarbeitung mit XML-Zugriff
│   ├── template_manager.py # Vorlagen-Management und LEK-Erstellung
│   └── task_selector.py    # Filterlogik
│   ├── build.ps1
│   ├── setup.ps1
│   ├── LEK-Bastler.spec
│   ├── build_version_info.txt
│   ├── REQUIREMENTS.txt
│   └── LIZENZ.txt
├── data/
│   ├── Aufgaben/           # Aufgabensammlungen und referenzierte Tabellen
│   ├── Lösungen/           # Separate Lösungsfassungen für Lehrkräfte
│   ├── Vorlagen/           # LEK-Vorlagen für verschiedene Themen
│   ├── config/             # Importregeln und Eingabehilfen
│   └── LEKs/               # Exportierte Lernerfolgskontroll-Dokumente
└── docs/                  # Aktuelle Projektdokumentation
```

**Team-Konvention (Stand: 2026-06-06):** Dateien unter `data/Aufgaben/*.docx` dürfen bis auf Weiteres grundsätzlich mitcommitted werden.

Für Auftragssteuerung und -koordination sowie Personalwirtschaft liegen separate Lösungsfassungen in `data/Lösungen/`.
Für einen Lösungsexport die passende Lösungsdatei gesondert laden und dieselben Aufgaben anhand des LEK-Protokolls auswählen;
eine automatische Zuordnung oder ein gemeinsamer Export erfolgen nicht. Antworten im Feld
„Lösungsmöglichkeit/Hinweis“ werden mitexportiert. Aufgaben- und Lösungsexport vor Weitergabe getrennt prüfen
und eindeutig benennen. Lösungen sind im Repository sowie in EXE und Release-ZIP enthalten und damit öffentlich zugänglich.
Die Anlage zur Personalwirtschaft-Aufgabe 37 liegt neben der Lösungsfassung und wird automatisch eingebettet;
sie enthält die berechnete Entgeltabrechnung.
Für Lohnsteuerlösungen gilt stets der in der jeweiligen Aufgabe abgebildete Tabellenauszug.
Weitere Hinweise und die Einordnung aller Daten stehen in `docs/DOKUMENTATION_ANWENDER.md`.

## 📝 Änderungsverlauf

Der konsolidierte Änderungsverlauf wird zentral in `docs/CHANGELOG.md` gepflegt.

## 🛠️ Technische Details

- **Python**: 3.13+
- **GUI**: tkinter
- **Word-Verarbeitung**: python-docx mit XML-Manipulation
- **Build**: PyInstaller für eigenständige .exe
- **Kompatibilität**: Windows 10/11

## 🔧 Build/Setup-Konvention

- Primäre Skripte: `src/build.ps1`, `src/setup.ps1`
- Root-Skripte `build.ps1` und `setup.ps1` sind Kompatibilitäts-Entrypoints.

## 🚀 GitHub Release-Automation

- Workflow: `.github/workflows/release.yml`
- Build-Trigger: Pull Requests nach `main` und jeder Push auf `main`
- Release-Trigger: Änderung von `FileVersion` auf `main` oder Push eines Tags im Format `vMAJOR.MINOR` (z. B. `v1.0`)
- Guard: Tag-Version muss exakt zur `FileVersion` aus `src/build_version_info.txt` passen
- Prüfungen: Regressionstests sowie Abgleich aller Lösungsdateien in EXE und ZIP mit den Repository-Dateien
- Ergebnis: Automatischer Build via `src/setup.ps1` + `src/build.ps1`; Releases veröffentlichen Windows-EXE, Release-ZIP und Release Notes als Assets mit dem Titel-Schema `LEK-Bastler v...`

Für jeden Build/Release wird zusätzlich eine Notes-Datei erzeugt:

- `release/RELEASE_NOTES_v<version>.md`

Sie dient als Basistext für den GitHub-Release-Eintrag.

## 💌 Einladung zum Testen

Der folgende Text kann direkt an Kolleginnen und Kollegen weitergeleitet werden:

> **Betreff: Lust, den LEK-Bastler auszuprobieren?**
>
> Liebe Kolleginnen und Kollegen,
>
> Lernerfolgskontrollen aus vorhandenen Aufgaben zusammenstellen – dabei soll der LEK-Bastler helfen. Er liest Aufgabensammlungen aus Word ein, lässt euch Aufgaben sichten und auswählen und erstellt daraus eine LEK als Word-Dokument. Tabellen, Listen und Formatierungen sollen dabei erhalten bleiben.
>
> Habt ihr 5–10 Minuten Zeit, das Werkzeug mit einer eigenen Aufgabensammlung zu testen? Ihr braucht einen Windows-Rechner, aber keine Python-Installation:
>
> 1. Das [aktuelle Windows-Release](https://github.com/GoroTech-Tools/LEK-Bastler/releases/latest) herunterladen, das ZIP-Archiv entpacken und die EXE starten.
> 2. Eine Word-Aufgabensammlung laden, Aufgaben auswählen und freigeben, optional die Vorschau ansehen und die LEK exportieren.
> 3. Das Ergebnis in Word öffnen und insbesondere Seitenumbrüche prüfen; bei Bedarf könnt ihr es dort nachbearbeiten.
>
> Die [Kurzcheckliste für den Anwendertest](https://github.com/GoroTech-Tools/LEK-Bastler/blob/main/docs/ANWENDERPRUEFUNG_KURZCHECKLISTE.md) begleitet euch Schritt für Schritt.
>
> Was hat gut funktioniert? Wo war etwas unklar oder fehlerhaft? Und welche Verbesserung wäre euch am wichtigsten? Ich freue mich über eure Rückmeldung – auch ein kurzer Eindruck hilft uns weiter.
>
> Vielen Dank fürs Ausprobieren!

## ✅ Qualitätssicherung

- Automatisierte Regressionstests: `tools/test_regression_core.py`
- Testfallmatrix: `memos/MEMO_REGRESSIONSTEST_MATRIX.md`
- Release-Checkliste: `docs/RELEASE_QA_CHECKLISTE.md`
- Release-Prozess: `docs/DOKUMENTATION_RELEASES.md`

### Anwenderprüfungen auf einen Blick

- **Kurztest (5–10 Minuten)**: `docs/ANWENDERPRUEFUNG_KURZCHECKLISTE.md`
- **Vollständige Anwenderprüfung**: `docs/ANWENDERPRUEFUNG_CHECKLISTE.md`

## 📚 Dokumentation

- Projekt: `docs/DOKUMENTATION_PROJEKT.md`
- Anwender: `docs/DOKUMENTATION_ANWENDER.md`
- Diagramme: `docs/DOKUMENTATION_DIAGRAMME.md`
- Technik: `docs/DOKUMENTATION_TECHNIK.md`
- Releases: `docs/DOKUMENTATION_RELEASES.md`
- Änderungen: `docs/CHANGELOG.md`
- Release-QA: `docs/RELEASE_QA_CHECKLISTE.md`
- Smoke-Test-Protokoll: `docs/RELEASE_SMOKETEST_PROTOKOLL.md`

Der empfohlene Einstieg ist: `README.md` → `docs/DOKUMENTATION_ANWENDER.md` → `docs/DOKUMENTATION_RELEASES.md`.

Die Artefakte zu Qualitätssicherung, Release-Ablauf und Änderungsverlauf bilden zusammen den Mindest-Qualitätsrahmen vor jedem Release.

## 📄 Lizenz

MIT License - Siehe src/LIZENZ.txt für Details
