#!/usr/bin/env bash
# Sync this repo's skills into ~/.claude/skills as symlinks. Run it on every machine after cloning or pulling.
# - Creates/refreshes a symlink for every <skill>/SKILL.md in the repo.
# - Removes symlinks whose repo target no longer exists (deleted skills).
# - Never touches real directories (non-symlink skills installed by other means).
set -euo pipefail

REPO="${SKILLS_REPO:-$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)}"
DEST="${CLAUDE_SKILLS:-$HOME/.claude/skills}"

[ -d "$REPO" ] || { echo "Repo not found: $REPO" >&2; exit 1; }
mkdir -p "$DEST"

added=0 kept=0 pruned=0

# Link every skill (a dir containing SKILL.md) from the repo, plus the nested Rex skills.
for dir in "$REPO"/*/ "$REPO"/rex/skills/*/; do
  s=$(basename "$dir")
  [ -f "$dir/SKILL.md" ] || continue
  if [ -L "$DEST/$s" ]; then
    kept=$((kept+1))
  elif [ -e "$DEST/$s" ]; then
    echo "skip (real dir, not a symlink): $s" >&2
    continue
  else
    added=$((added+1))
  fi
  ln -snf "${dir%/}" "$DEST/$s"
done

# Prune dangling symlinks that pointed into the repo but no longer resolve.
for link in "$DEST"/*; do
  [ -L "$link" ] || continue
  if [ ! -e "$link" ] && [[ "$(readlink "$link")" == "$REPO"/* ]]; then
    rm "$link"; echo "pruned dangling: $(basename "$link")" >&2
    pruned=$((pruned+1))
  fi
done

echo "Synced: $added added, $kept refreshed, $pruned pruned -> $DEST"
