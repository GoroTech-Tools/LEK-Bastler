# DOKUMENTATION_DIAGRAMME

Dieses Verzeichnis bündelt die ausgelagerten Mermaid-Quellen und die daraus erzeugten SVG-Grafiken für den LEK-Bastler.

## Speicherort

- `docs/diagramme/`

## Enthaltene Dateien

### Grafikdateien (SVG)

- `docs/diagramme/anwender_ablauf.svg`
- `docs/diagramme/technik_systemuebersicht.svg`
- `docs/diagramme/release_pipeline.svg`

### Quell-Dateien (Mermaid)

- `docs/diagramme/anwender_ablauf.mmd`
- `docs/diagramme/technik_systemuebersicht.mmd`
- `docs/diagramme/release_pipeline.mmd`
- `docs/diagramme/mermaid_config.json` (Graustufen-Theme für den Renderer)

## Einbindung in die Dokumentation

- Anwenderfluss: `docs/DOKUMENTATION_ANWENDER.md`
- Techniküberblick: `docs/DOKUMENTATION_TECHNIK.md`
- Release-Ablauf: `docs/DOKUMENTATION_RELEASES.md`

## Empfohlene Positionierung (aktueller Stand)

- `anwender_ablauf.svg`
  - Position: direkt nach Abschnitt **Typischer Ablauf** in `docs/DOKUMENTATION_ANWENDER.md`
  - Zweck: Schrittfolge Auswahl → Freigabe → Export visuell verdichten
- `technik_systemuebersicht.svg`
  - Position: direkt nach Abschnitt **Pfadkonzept/Systemübersicht** in `docs/DOKUMENTATION_TECHNIK.md`
  - Zweck: Modul- und Datenflüsse inkl. Wizard/ImportSession auf einen Blick
- `release_pipeline.svg`
  - Position: direkt nach Abschnitt **GitHub Release-Workflow** in `docs/DOKUMENTATION_RELEASES.md`
  - Zweck: Build-, QA- und Publishing-Kette transparent machen

## Visuelle Legende (einheitliche Graustufen)

Die Mermaid-Quellen verwenden ausschließlich Graustufen. Die Klassen ordnen Diagrammelemente nach ihrer Funktion:

- `ui` = Benutzeroberfläche / Steuerung
- `process` = Verarbeitung / Modul-Logik
- `quality` = Prüfung / Freigabe / QA
- `decision` = Entscheidung / Gating
- `data` = Dateien, Ordner, Konfigurationen
- `release` = Build-/Release-Artefakte

## Starter-Snippet für neue Diagramme

Für neue Mermaid-Diagramme kann dieses kompakte Grundgerüst direkt übernommen werden:

```mermaid
flowchart LR
    A[Beispiel UI] --> B[Beispiel Prozess]
    B --> C{Entscheidung}
    C -->|Ja| D[Qualität/Prüfung]
    C -->|Nein| E[Datenziel]
    D --> F[Release-Artefakt]

    classDef ui fill:#F5F5F5,stroke:#333333,color:#111111,stroke-width:1.4px;
    classDef process fill:#E5E5E5,stroke:#333333,color:#111111,stroke-width:1.4px;
    classDef data fill:#F0F0F0,stroke:#333333,color:#111111,stroke-width:1.4px;
    classDef quality fill:#D9D9D9,stroke:#333333,color:#111111,stroke-width:1.4px;
    classDef decision fill:#C7C7C7,stroke:#333333,color:#111111,stroke-width:1.4px;
    classDef release fill:#E0E0E0,stroke:#333333,color:#111111,stroke-width:1.4px;

    class A ui;
    class B process;
    class C decision;
    class D quality;
    class E data;
    class F release;

    linkStyle default stroke:#555555,stroke-width:1.9px;
```

Hinweis: `linkStyle` mit `stroke` und `stroke-width` ist bewusst mermaid-cli-kompatibel gehalten.
Beim Rendern der SVG-Dateien die Theme-Konfiguration mit `-c docs/diagramme/mermaid_config.json` angeben,
damit auch die von Mermaid erzeugten Standard- und Fehlerstile in Graustufen bleiben.

### Mini Do/Don’t (Render-stabil)

- ✅ Do: Ausschließlich Graustufen für Flächen, Konturen, Text und Verbindungslinien verwenden.
- ✅ Do: In `linkStyle` nur `stroke` und `stroke-width` verwenden.
- ✅ Do: Einrückungen mit Spaces statt Tabs schreiben (auch im Mermaid-Codeblock).
- ✅ Do: Klassen (`classDef`) zentral definieren und per `class ...` zuweisen.
- ❌ Don’t: `color` in `linkStyle` nutzen (führt in mermaid-cli häufig zu Parse-Fehlern).
- ❌ Don’t: Farbige oder benannte Farbtöne in Mermaid-Stilen verwenden.
- ❌ Don’t: Mischformatierung aus Tabs/Spaces verwenden.
- ❌ Don’t: Nicht validierte Stilattribute „auf Verdacht“ einführen.

## Hinweis

Die Mermaid-Dateien sind die pflegbaren Quellen. Die SVG-Dateien dienen als direkt einbindbare Grafiken für GitHub, VS Code und Release-Dokumentation.
