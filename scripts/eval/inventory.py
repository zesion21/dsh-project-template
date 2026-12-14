"""Emit review candidates with source locations; --summary only prints file counts."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[2]


def markdown_blocks(lines):
    start = 0
    fence = ""
    for number, line in enumerate(lines):
        trimmed = line.strip()
        marker = re.match(r"^(`{3,}|~{3,})", trimmed)
        if fence:
            if trimmed.startswith(fence) and not trimmed[len(fence):].strip(fence[0]):
                yield start + 1, number + 1, "example", "\n".join(lines[start:number + 1])
                fence = ""
                start = number + 1
            continue
        boundary = not trimmed or marker or re.match(r"^(#{1,6} |[-*+] |\d+[.)] |\|)", trimmed)
        if boundary and start < number:
            yield start + 1, number, "text", "\n".join(lines[start:number])
        if marker:
            fence = marker.group(1)
            start = number
        elif boundary:
            start = number if trimmed else number + 1
    if start < len(lines):
        yield start + 1, len(lines), "example" if fence else "text", "\n".join(lines[start:])


def records(path):
    if path.suffix == ".csv":
        with path.open(encoding="utf-8-sig", newline="") as source:
            reader = csv.reader(source)
            headers = next(reader, [])
            start = reader.line_num + 1
            for row in reader:
                yield start, reader.line_num, "data", json.dumps(dict(zip(headers, row)), ensure_ascii=False)
                start = reader.line_num + 1
    else:
        yield from markdown_blocks(path.read_text(encoding="utf-8-sig").splitlines())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--summary", action="store_true")
    options = parser.parse_args()
    listed = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=ROOT
    ).decode().split("\0")
    for name in sorted(set(listed)):
        path = ROOT / name
        if not path.is_file() or name.startswith("scripts/eval/"):
            continue
        in_skill = name.startswith(".dsh/skills/")
        if path.suffix != ".md" and not (in_skill and path.suffix in {".csv", ".txt", ".vue"}):
            continue
        count = 0
        for start, end, kind, content in records(path):
            count += 1
            if not options.summary:
                digest = hashlib.sha256(content.encode()).hexdigest()
                print(json.dumps(dict(path=name, start=start, end=end, kind=kind,
                                      sha256=digest, text=content), ensure_ascii=False))
        if options.summary:
            print(json.dumps(dict(path=name, blocks=count), ensure_ascii=False))


if __name__ == "__main__":
    main()
