#!/usr/bin/env python3

import argparse
import datetime
import os
import re
import sys
from pathlib import Path

GRAPH = Path(os.environ.get("LOGSEQ_GRAPH", Path.home() / "Documents" / "logseq")).resolve()

UNSAFE = {
    ":": "%3A",
    "?": "%3F",
    "*": "%2A",
    '"': "%22",
    "<": "%3C",
    ">": "%3E",
    "|": "%7C",
    "/": "-",
    "\\": "-",
}

HEADING = re.compile(r"^(?:- )?## ")


def fail(message: str) -> None:
    print(f"error: {message}", file=sys.stderr)
    raise SystemExit(1)


def graph_root() -> Path:
    if not GRAPH.is_dir():
        fail(f"graph not found: {GRAPH}")
    return GRAPH


def inside_graph(path: Path) -> Path:
    root = graph_root()
    resolved = path.resolve()
    if root not in resolved.parents and resolved != root:
        fail(f"refusing to write outside graph: {resolved}")
    return resolved


def read_text(args: argparse.Namespace) -> str:
    if args.text is not None:
        text = "\n".join(args.text)
    else:
        text = sys.stdin.read()
    text = text.strip("\n")
    if not text.strip():
        fail("empty text")
    return text


def render_block(text: str) -> list[str]:
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    if not lines:
        fail("empty text")
    first = lines[0][2:] if lines[0].startswith("- ") else lines[0]
    out = [f"- {first}"]
    for line in lines[1:]:
        child = line[2:] if line.startswith("- ") else line
        out.append(f"\t- {child}")
    return out


def append_lines(path: Path, lines: list[str]) -> None:
    target = inside_graph(path)
    target.parent.mkdir(parents=True, exist_ok=True)
    existing = target.read_text() if target.exists() else ""
    if existing and not existing.endswith("\n"):
        existing += "\n"
    separator = "" if not existing or existing.endswith("\n\n") else ""
    target.write_text(existing + separator + "\n".join(lines) + "\n")
    print(target)


def journal_path(day: str | None) -> Path:
    if day:
        try:
            parsed = datetime.datetime.strptime(day, "%Y_%m_%d").date()
        except ValueError:
            fail("date must match YYYY_MM_DD")
    else:
        parsed = datetime.date.today()
    return graph_root() / "journals" / f"{parsed.strftime('%Y_%m_%d')}.md"


def page_path(title: str) -> Path:
    name = title.strip()
    if not name or name in {".", ".."}:
        fail("invalid page title")
    for char, replacement in UNSAFE.items():
        name = name.replace(char, replacement)
    return inside_graph(graph_root() / "pages" / f"{name}.md")


def append_section(path: Path, section: str, lines: list[str]) -> None:
    target = inside_graph(path)
    target.parent.mkdir(parents=True, exist_ok=True)
    content = target.read_text() if target.exists() else ""

    heading = f"- ## {section}"
    lines_out = content.splitlines()
    start = None
    for index, line in enumerate(lines_out):
        if HEADING.match(line) and line.split("## ", 1)[-1].strip() == section:
            start = index
            break

    if start is None:
        lines_out.append(heading)
        insert_at = len(lines_out)
    else:
        insert_at = len(lines_out)
        for index in range(start + 1, len(lines_out)):
            if HEADING.match(lines_out[index]):
                insert_at = index
                break

    block = render_block("\n".join(lines))
    lines_out[insert_at:insert_at] = block
    target.write_text("\n".join(lines_out).rstrip("\n") + "\n")
    print(target)


def main() -> None:
    parser = argparse.ArgumentParser(description="Append notes to a Logseq graph")
    sub = parser.add_subparsers(dest="command", required=True)

    journal = sub.add_parser("journal", help="append to today's journal")
    journal.add_argument("--date", help="journal date as YYYY_MM_DD")
    journal.add_argument("--text", nargs="*", help="entry text; stdin if omitted")

    page = sub.add_parser("page", help="append to a page section")
    page.add_argument("title")
    page.add_argument("--section", default="opencode Log")
    page.add_argument("--text", nargs="*", help="entry text; stdin if omitted")

    args = parser.parse_args()
    if args.command == "journal":
        append_lines(journal_path(args.date), render_block(read_text(args)))
    else:
        if not args.section.strip():
            fail("empty section name")
        append_section(page_path(args.title), args.section.strip(), read_text(args).splitlines())


if __name__ == "__main__":
    main()
