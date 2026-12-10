#!/usr/bin/env bash
# Link the shared Rex config and Rex skills from this repo into place.
# Safe to run again. A config file or folder already there that isn't our symlink is moved to <name>.bak.<timestamp>.
# Skill links follow sync-skills.sh: anything not linking into this repo is left alone with a warning.
#
#   ~/.config/rex/init.lua   -> rex/config/init.lua
#   ~/.config/rex/scripts    -> rex/config/scripts
#   ~/.claude/skills/<name>  -> rex/skills/<name>   (if ~/.claude/skills exists)
#   ~/.agents/skills/<name>  -> rex/skills/<name>   (if ~/.agents/skills exists; Codex reads it)
#   ~/.codex/skills/<name>   -> rex/skills/<name>   (if ~/.codex/skills exists and isn't a link to this repo)
#
# Machine-specific actions and overrides go in ~/.config/rex/local.lua, which this script never touches.
# Afterwards run: rex config check && rex config reload
set -euo pipefail

REX_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(dirname "$REX_DIR")"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/rex"
STAMP="$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$1" dest="$2"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok       $dest"
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.bak.$STAMP"
    echo "backup   $dest -> $dest.bak.$STAMP"
  fi
  ln -s "$src" "$dest"
  echo "linked   $dest -> $src"
}

# Same ownership rules as sync-skills.sh: only replace links that point into this repo or are dangling.
# A backup would stay in the skills folder and load as a second copy of the skill.
link_skill() {
  local src="$1" dest="$2" target
  if [ -L "$dest" ]; then
    target="$(readlink "$dest")"
    if [ "$target" = "$src" ]; then
      echo "ok       $dest"
      return
    fi
    if [[ "$target" == "$REPO_DIR"/* ]] || [ ! -e "$dest" ]; then
      ln -snf "$src" "$dest"; echo "relinked $dest -> $src"; return
    fi
    echo "skip     $dest (link owned elsewhere: $target)"
    return
  fi
  if [ -e "$dest" ]; then
    echo "skip     $dest (real folder, not a symlink)"
    return
  fi
  ln -s "$src" "$dest"
  echo "linked   $dest -> $src"
}

mkdir -p "$CONFIG_DIR"
link "$REX_DIR/config/init.lua" "$CONFIG_DIR/init.lua"
link "$REX_DIR/config/scripts" "$CONFIG_DIR/scripts"

for skills_dir in "$HOME/.claude/skills" "$HOME/.agents/skills" "$HOME/.codex/skills"; do
  if [ ! -d "$skills_dir" ]; then
    echo "skip     $skills_dir (not found)"
    continue
  fi
  # A skills folder inside this repo (e.g. a link to it) would get links written into the working copy.
  case "$(cd "$skills_dir" && pwd -P)/" in
    "$REPO_DIR"/*) echo "skip     $skills_dir (points into this repo)"; continue ;;
  esac
  for skill in "$REX_DIR"/skills/*/; do
    skill="${skill%/}"
    [ -f "$skill/SKILL.md" ] || continue
    link_skill "$skill" "$skills_dir/$(basename "$skill")"
  done
done

if [ ! -e "$CONFIG_DIR/local.lua" ]; then
  echo "note     no $CONFIG_DIR/local.lua; create it for machine-specific actions (optional)"
fi
