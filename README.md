# LEK-Bastler

Der LEK-Bastler ist ein Windows-Desktopwerkzeug, mit dem Sie aus Word-Aufgabensammlungen Lernerfolgskontrollen (LEKs) erstellen. Aufgaben werden ausgewählt und geprüft; beim Export bleiben wichtige Word-Strukturen wie Tabellen, Listen und Formatierungen erhalten.

**[Aktuelles Release herunterladen](https://github.com/GoroTech-Tools/LEK-Bastler/releases/latest)**

## Funktionen

- Word-Aufgabensammlungen laden, Aufgaben filtern, auswählen und freigeben
- Zusammengehörige Haupt- und Unteraufgaben als Gruppe behandeln
- LEKs mit Vorlagen erstellen und die Ausgabe vor dem Export prüfen
- Zu einem Export automatisch eine separate Lösungs-LEK mit denselben Aufgaben erzeugen
- Fehlende Lösungen melden und die übrigen verfügbaren Lösungen trotzdem exportieren
- Aufgaben und Lösungen gemeinsam bearbeiten, einschließlich geführter Textänderungen oder optionaler Bearbeitung mit einem lokalen Ollama-Modell
- Referenzierte Word-Anlagen bei der gemeinsamen Bearbeitung als Kopien übernehmen und neu verknüpfen
- Eigenständige Windows-Anwendung bereitstellen; Python ist für die Release-Version nicht erforderlich

## Schnellstart für Windows

1. Laden Sie das [aktuelle Release](https://github.com/GoroTech-Tools/LEK-Bastler/releases/latest) herunter.
2. Entpacken Sie `LEK-Bastler_<Version>.zip`.
3. Starten Sie `LEK-Bastler_<Version>.exe`.
4. Laden Sie eine Word-Aufgabensammlung, wählen Sie Aufgaben aus und geben Sie diese frei.
5. Prüfen Sie die Gesamtausgabe bei Bedarf und starten Sie den Export.

Der Export legt die LEK, eine separate Lösungs-LEK und eine Protokolldatei mit den verwendeten Aufgabennummern ab. Prüfen Sie beide Word-Dateien vor der Verwendung fachlich und kontrollieren Sie insbesondere Seitenumbrüche und visuelle Markierungen in Lösungen.

![Anwenderablauf LEK-Bastler](docs/diagramme/anwender_ablauf.svg)

### Optionales KI-Setup

Das zusätzliche `LEK-Bastler_<Version>_KI-Setup.zip` richtet die Anwendung für den aktuellen Windows-Benutzer ein. Es lädt Ollama und das Modell Qwen3 4B herunter; dafür werden eine Internetverbindung und mehrere Gigabyte freier Speicherplatz benötigt. Nach der Einrichtung läuft die KI-Bearbeitung lokal. Der direkte Download des KI-Setups kann derzeit mit einem Timeout fehlschlagen. Details stehen in der [Anwenderdokumentation](docs/DOKUMENTATION_ANWENDER.md).

## Wichtige Hinweise zu Daten und Lösungen

- Die Lösungsdateien in `data/Lösungen/` werden in der Anwendung und in den Release-Paketen mitgeliefert und sind damit öffentlich zugänglich. Sie enthalten keine vertraulichen Inhalte.
- Bei der gemeinsamen KI-Bearbeitung werden Dokumentinhalte an eine lokale Ollama-Adresse gesendet; externe Hosts und Weiterleitungen werden blockiert. Prüfen Sie fachliche Änderungen des Sprachmodells vor der Verwendung.
- Für Lohnsteuerlösungen ist stets der in der jeweiligen Aufgabe abgebildete Tabellenauszug maßgeblich. Die Excel-Datei `data/Aufgaben/Personalwirtschaft/Lohnsteuer_2026_West_monatlich.xlsx` ist hierfür ungeeignet und wird nicht mit dem Release ausgeliefert.
- Die Anlage zur Personalwirtschaft-Aufgabe 37 liegt unter `data/Lösungen/` und wird beim Lösungsexport automatisch eingebettet.

## Python-Entwicklung

Voraussetzung ist Python 3.13 unter Windows. Erstellen Sie die virtuelle Umgebung und installieren Sie die Abhängigkeiten:

```powershell
.\src\setup.ps1
```

Starten Sie die Anwendung anschließend mit der Python-Installation aus der virtuellen Umgebung:

```powershell
.\.venv\Scripts\python.exe src\main.py
```

Die primären Build-Skripte sind `src/setup.ps1` und `src/build.ps1`. Die Skripte `setup.ps1` und `build.ps1` im Repository-Root dienen als Kompatibilitäts-Entrypoints.

## Projektstruktur

```text
src/       Anwendung, Word-Verarbeitung, Vorlagen und Build-Konfiguration
data/
  Aufgaben/  Aufgabensammlungen und referenzierte Anlagen
  Lösungen/  Separate Lösungsfassungen und Anlagen
  Vorlagen/  Word-Vorlagen
  config/    Importregeln und Eingabehilfen
docs/      Anwender-, Projekt-, Technik- und Release-Dokumentation
tools/     Regressionstests und Hilfswerkzeuge
memos/     Projektentscheidungen und Umsetzungsmemos
release/   Release Notes
```

## Dokumentation und Qualitätssicherung

- [Anwenderdokumentation](docs/DOKUMENTATION_ANWENDER.md)
- [Projektdokumentation](docs/DOKUMENTATION_PROJEKT.md)
- [Technische Dokumentation](docs/DOKUMENTATION_TECHNIK.md)
- [Release-Prozess](docs/DOKUMENTATION_RELEASES.md)
- [Änderungsverlauf](docs/CHANGELOG.md)
- [Anwender-Kurzcheckliste](docs/ANWENDERPRUEFUNG_KURZCHECKLISTE.md) und [vollständige Anwenderprüfung](docs/ANWENDERPRUEFUNG_CHECKLISTE.md)
- Regressionstests: `python tools/test_regression_core.py`

Der Versionsstand wird in `src/build_version_info.txt` gepflegt. Pull Requests und Pushes auf `main` lösen den Build-Workflow aus; ein Release wird bei einer Versionsänderung auf `main` oder einem passenden Versions-Tag erstellt. Der genaue Ablauf ist in der [Release-Dokumentation](docs/DOKUMENTATION_RELEASES.md) beschrieben.

## Lizenz

MIT License – Details stehen in `src/LIZENZ.txt`.
