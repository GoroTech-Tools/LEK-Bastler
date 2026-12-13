# DOKUMENTATION_RELEASES

## Ziel

Diese Dokumentation beschreibt den standardisierten Build- und Release-Ablauf für den LEK-Bastler.

## Versionierungsquelle

- Maßgeblich ist `src/build_version_info.txt` (`FileVersion`)
- Neue Versionsnummern und Git-Tags folgen dem Format `MAJOR.MINOR` bzw. `vMAJOR.MINOR`, beginnend mit `v1.0`.
- Windows-Versionsressourcen verwenden weiterhin vier Zahlen, z. B. `(1, 0, 0, 0)` für `1.0`.
- Tag und `FileVersion` müssen exakt übereinstimmen
- Frühere Releases und ihre dreiteiligen Versionsnummern bleiben als Historie erhalten.

## Build-Artefakte

Nach `src/build.ps1` entstehen:

- EXE (Zwischenartefakt): `dist/LEK-Bastler.exe`
- Deploy-Ordner: `dist/LEK-Bastler_<Version>/`
- Deploy-EXE: `dist/LEK-Bastler_<Version>/LEK-Bastler_<Version>.exe`
- Release-ZIP: `release/LEK-Bastler_<Version>.zip`
- Release Notes: `release/RELEASE_NOTES_v<Version>.md`

## GitHub Release-Workflow

Workflow-Datei: `.github/workflows/release.yml`

![Release-Pipeline LEK-Bastler](diagramme/release_pipeline.svg)

Pull Requests nach `main` und jeder Push auf `main` lösen automatisch einen Build aus. Wird dabei `FileVersion` in `src/build_version_info.txt` geändert, erstellt und veröffentlicht der Workflow zusätzlich automatisch ein GitHub-Release mit dem passenden `vMAJOR.MINOR`-Tag. Ein vorhandener Release-Tag wird nicht überschrieben.

Der Workflow:

1. Liest die Version aus `src/build_version_info.txt`
2. Prüft bei Tag-Builds das Tag-Format und die Übereinstimmung mit `FileVersion`
3. Führt `src/setup.ps1` und `src/build.ps1` aus
4. Führt Regressionstests aus, prüft alle Lösungsdateien bytegenau und den Ausschluss der Lohnsteuer-Excel-Datei in EXE und ZIP
5. Lädt die Build-Artefakte als Workflow-Artefakte hoch
6. Erstellt bei geänderter `FileVersion` auf `main` automatisch das Release und veröffentlicht Windows-EXE, Release-ZIP und Release Notes
7. Behält manuelle Release-Builds über `vMAJOR.MINOR`-Tags bei

Release-Titel-Schema:

- `LEK-Bastler v...`

## Checkliste vor Release

1. `docs/CHANGELOG` bzw. Projektdokumentation aktualisieren
2. Regressionstest-Suite ausführen (`tools/test_regression_core.py`)
3. Smoke-Test gemäß `docs/RELEASE_QA_CHECKLISTE.md`
4. Version in `src/build_version_info.txt` erhöhen und Änderungen nach `main` pushen/mergen

## Hinweise

- Release Notes werden pro Version automatisch erzeugt und als Release-Body genutzt, falls noch keine Notizen für die Version vorhanden sind.
- Die Release Notes enthalten einen Abschnitt `Download` mit einem direkten Link zum versionierten ZIP im GitHub Release.
- Ein automatisches Release wird nur bei einer Änderung der `FileVersion` ausgelöst; reine Code- oder Dokumentationsänderungen bauen automatisch, veröffentlichen aber kein Release.
- Veröffentlichte Releases werden ausdrücklich als aktuellstes Release markiert, auch beim Neustart mit `v1.0`.
- Die Reihenfolge der GitHub-Release-Liste lässt sich im Workflow nicht festlegen; das als aktuell markierte
  Release ist direkt über [releases/latest](https://github.com/GoroTech-Tools/LEK-Bastler/releases/latest) erreichbar.
- Die Daten unter `data/` werden in die EXE eingebettet und im ZIP ausgeliefert, mit Ausnahme der für
  Lösungen ungeeigneten `data/Aufgaben/Personalwirtschaft/Lohnsteuer_2026_West_monatlich.xlsx`.
  Die Lösungsfassungen sind öffentlich. Vor einem Release Inhalt und Weitergabe fachlich prüfen.
- Der Workflow ist absichtlich strikt, um Versionsdrift zwischen Tag und Binärversion zu verhindern.
