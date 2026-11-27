#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

for skill_md in "$ROOT"/skills/*/SKILL.md; do
  [ -f "$skill_md" ] || continue
  dir=$(dirname "$skill_md")
  name=$(basename "$dir")
  desc=$(sed -n 's/^description:[[:space:]]*//p' "$skill_md" | head -n 1)
  printf '%s\t%s\n' "$name" "$desc"
done | sort
