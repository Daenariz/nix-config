---
name: logseq-second-brain
description: Dokumentiert abgeschlossene Arbeit und dauerhaftes Wissen im Logseq-Graph unter ~/Documents/logseq (Tages-Journal plus Projekt- oder Themenseite, append-only, deutsch). Verwenden, wenn eine Aufgabe abgeschlossen ist oder Ergebnisse, Entscheidungen, Kontext oder TODOs festgehalten werden sollen.
---

# Logseq Second Brain

## Graph

- Pfad: `~/Documents/logseq` (absolut `/home/susagi/Documents/logseq`)
- Journals: `journals/YYYY_MM_DD.md` (z. B. `journals/2026_12_16.md`)
- Seiten: `pages/<Titel>.md` (z. B. `pages/NixOS.md`)
- Dateinamen: `:` als `%3A` kodieren (z. B. `POC%3A ...`); `/ ? * " < > |` im Titel vermeiden
- Journal-Titel für Links: Default-Format `MMM do, yyyy`, also `[[Dec 16th, 2026]]`

## Format

- Jeder Block beginnt mit `- `; Kindblöcke mit Tab + `- `
- Marker: `TODO`, `DOING`, `DONE`
- Properties: `tags::`, `template::`
- Hubs: `[[NixOS]]`, `[[Projektideen]]`, `[[Tasks]]`, `[[Studium]]`, `[[Arbeit]]`, `[[Kokushi Musou]]`
- Deutsch, knapp, keine erfundenen Fakten
- NIEMALS Secrets, API-Keys, Tokens, Passwörter oder entschlüsselte SOPS-Werte notieren

## Ablauf nach einer Session

1. Thema bestimmen und passende Seite wählen; bestehende Seite bevorzugen (`NixOS`, `Projektideen`, `Tasks`, ...).
2. Journal-Eintrag an `journals/YYYY_MM_DD.md` anhängen, Datei bei Bedarf anlegen:
   - Session-Kopf mit Thema und `[[Links]]`
   - Kindblöcke für Ziel, Ergebnis, geänderte Dateien/Commits und offene `TODO`s
3. Eintrag auf der Projektseite unter `- ## opencode Log` anhängen, Abschnitt bei Bedarf anlegen; Datum mit Journal-Link.
4. Seite von einem passenden Hub (z. B. `[[Tasks]]`) verlinken, falls noch nicht verlinkt.
5. Append-only: bestehende Blöcke nie umschreiben, neue Blöcke ans Ende des Journals bzw. Abschnitts setzen.
6. Bei Unsicherheit nichts erfinden, sondern einen `TODO` mit offener Frage notieren.

## Helfer

`scripts/append_entry.py` hängt korrekt formatierte Blöcke an, ohne Bestehendes zu ändern. Erste Eingabezeile wird der Hauptblock, jede weitere Zeile ein Kindblock.

```bash
printf '%s\n' "Session: Logseq-Skill eingerichtet [[NixOS]]" "Ergebnis: Skill, Permission und AGENTS-Regel ergänzt" "TODO In neuem Logseq-Index prüfen" \
  | python3 scripts/append_entry.py journal

printf '%s\n' "2026-12-16 Second Brain eingerichtet ([[Dec 16th, 2026]])" \
  | python3 scripts/append_entry.py page "NixOS" --section "opencode Log"
```

Das Script schreibt ausschließlich innerhalb des Graphen und gibt den geänderten Pfad aus.
