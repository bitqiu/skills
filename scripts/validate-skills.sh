#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

python3 - "$ROOT" <<'PY'
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

root = Path(sys.argv[1]).resolve()
skills_dir = root / "skills"
errors = []

if not skills_dir.is_dir():
    print("FAIL missing skills/ directory")
    sys.exit(1)

skill_dirs = sorted(p for p in skills_dir.iterdir() if p.is_dir() and not p.name.startswith("."))
if not skill_dirs:
    print("FAIL no skill directories found under skills/")
    sys.exit(1)

name_re = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
link_re = re.compile(r"!?\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
seen_names = set()


def parse_frontmatter(text: str):
    match = re.match(r"\A---\r?\n(.*?)\r?\n---(?:\r?\n|\Z)(.*)\Z", text, re.S)
    if not match:
        return None, None, "must start with --- delimited YAML frontmatter"
    raw_meta, body = match.group(1), match.group(2)
    meta = {}
    current_key = None
    for raw_line in raw_meta.splitlines():
        if not raw_line.strip() or raw_line.lstrip().startswith("#"):
            continue
        if re.match(r"^[A-Za-z0-9_-]+\s*:", raw_line):
            key, val = raw_line.split(":", 1)
            key = key.strip()
            val = val.strip()
            if key in meta:
                return None, None, f"duplicate frontmatter key: {key}"
            if len(val) >= 2 and val[0] == val[-1] and val[0] in ("'", '"'):
                val = val[1:-1]
            meta[key] = val
            current_key = key
        elif current_key and raw_line.startswith((" ", "\t")):
            sep = " " if meta[current_key] else ""
            meta[current_key] = f"{meta[current_key]}{sep}{raw_line.strip()}"
        else:
            return None, None, f"invalid frontmatter line: {raw_line}"
    return meta, body, None


def strip_code_blocks(text: str) -> str:
    text = re.sub(r"```.*?```", "", text, flags=re.S)
    text = re.sub(r"`[^`\n]+`", "", text)
    return text


for d in skill_dirs:
    skill_md = d / "SKILL.md"
    rel_skill = skill_md.relative_to(root)
    if not skill_md.is_file():
        errors.append(f"{d.relative_to(root)}: missing SKILL.md")
        continue
    try:
        content = skill_md.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as exc:
        errors.append(f"{rel_skill}: {exc}")
        continue

    meta, body, err = parse_frontmatter(content)
    if err:
        errors.append(f"{rel_skill}: {err}")
        continue

    name = meta.get("name", "").strip()
    desc = meta.get("description", "").strip()

    if not name:
        errors.append(f"{rel_skill}: missing name")
    elif len(name) > 64 or not name_re.fullmatch(name):
        errors.append(f"{rel_skill}: invalid name '{name}'")
    elif name != d.name:
        errors.append(f"{rel_skill}: name '{name}' does not match directory '{d.name}'")
    elif name in seen_names:
        errors.append(f"{rel_skill}: duplicate skill name '{name}'")
    else:
        seen_names.add(name)

    if not desc:
        errors.append(f"{rel_skill}: missing description")
    elif len(desc) > 1024:
        errors.append(f"{rel_skill}: description exceeds 1024 characters")

    if not body or not body.strip():
        errors.append(f"{rel_skill}: instruction body is empty")

    for md_file in sorted(d.rglob("*.md")):
        try:
            md_text = md_file.read_text(encoding="utf-8")
        except (OSError, UnicodeError) as exc:
            errors.append(f"{md_file.relative_to(root)}: {exc}")
            continue
        if not md_text.strip():
            errors.append(f"{md_file.relative_to(root)}: file is empty")
            continue
        for target in link_re.findall(strip_code_blocks(md_text)):
            url = urlsplit(target)
            if url.scheme or url.netloc or not url.path:
                continue
            dest = (md_file.parent / unquote(url.path)).resolve()
            if not dest.is_relative_to(root) or not dest.exists():
                errors.append(f"{md_file.relative_to(root)}: broken relative link '{target}'")

if errors:
    for item in errors:
        print(f"FAIL {item}")
    sys.exit(1)

print(f"PASS validated {len(skill_dirs)} skill(s): {', '.join(sorted(seen_names))}")
PY
