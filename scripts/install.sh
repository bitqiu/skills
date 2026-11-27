#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
DEST=${SKILLS_HOME:-${HOME}/.agents/skills}
TARGET_SKILL=${1:-}

"$ROOT/scripts/validate-skills.sh"
mkdir -p "$DEST"

install_one() {
  skill_dir=$1
  name=$(basename "$skill_dir")
  target="$DEST/$name"
  if [ "${FORCE:-0}" != "1" ] && [ -e "$target" ]; then
    echo "目标已存在，已跳过：$target（使用 FORCE=1 覆盖）" >&2
    exit 1
  fi
  rm -rf "$target"
  cp -R "$skill_dir" "$target"
  echo "已安装 $name -> $target"
}

if [ -n "$TARGET_SKILL" ]; then
  if [ ! -d "$ROOT/skills/$TARGET_SKILL" ]; then
    echo "未找到 skill：$TARGET_SKILL" >&2
    exit 1
  fi
  install_one "$ROOT/skills/$TARGET_SKILL"
else
  for skill in "$ROOT"/skills/*; do
    [ -d "$skill" ] || continue
    install_one "$skill"
  done
fi
