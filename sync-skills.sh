#!/usr/bin/env bash
# Sync this repo's skills into ~/.claude/skills as symlinks. Run it on every machine after cloning or pulling.
# - Links every <skill>/SKILL.md in the repo root, plus the nested rex/skills/*.
# - Only replaces links that point into this repo or are dangling: working links owned by anything else are left alone.
# - Prunes managed links whose target is gone or no longer has a SKILL.md.
# - Never touches real directories (skills installed by other means).
# - Refuses a destination inside the repo, so it never writes into the working copy.
set -euo pipefail

REPO="${SKILLS_REPO:-$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")}"
DEST="${CLAUDE_SKILLS:-$HOME/.claude/skills}"

[ -d "$REPO" ] || { echo "Repo not found: $REPO" >&2; exit 1; }
REPO="$(cd "$REPO" && pwd -P)"
mkdir -p "$DEST"
DEST="$(cd "$DEST" && pwd -P)"

case "$DEST/" in
  "$REPO"/*) echo "Refusing to link into the repo itself: $DEST" >&2; exit 1 ;;
esac

added=0 unchanged=0 refreshed=0 skipped=0 pruned=0

for dir in "$REPO"/*/ "$REPO"/rex/skills/*/; do
  src="${dir%/}"
  [ -f "$src/SKILL.md" ] || continue
  s=$(basename "$src")
  link="$DEST/$s"
  if [ -L "$link" ]; then
    target=$(readlink "$link")
    if [ "$target" = "$src" ]; then
      unchanged=$((unchanged+1))
      continue
    fi
    # Ours (points into the repo) or dangling (e.g. the repo moved): safe to repoint.
    if [[ "$target" == "$REPO"/* ]] || [ ! -e "$link" ]; then
      refreshed=$((refreshed+1))
    else
      echo "skip (link owned elsewhere: $target): $s" >&2
      skipped=$((skipped+1))
      continue
    fi
  elif [ -e "$link" ]; then
    echo "skip (real dir, not a symlink): $s" >&2
    skipped=$((skipped+1))
    continue
  else
    added=$((added+1))
  fi
  ln -snf "$src" "$link"
done

# Prune managed links whose target no longer holds a skill.
for link in "$DEST"/*; do
  [ -L "$link" ] || continue
  target=$(readlink "$link")
  case "$target" in "$REPO"/*) ;; *) continue ;; esac
  if [ ! -f "$target/SKILL.md" ]; then
    rm "$link"; echo "pruned: $(basename "$link")" >&2
    pruned=$((pruned+1))
  fi
done

echo "Synced: $added added, $refreshed refreshed, $unchanged unchanged, $skipped skipped, $pruned pruned -> $DEST"
