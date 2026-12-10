#!/usr/bin/env bash
# Regression tests for sync-skills.sh and rex/install.sh. Each case runs against a throwaway
# copy of the repo and a throwaway HOME, so no real skills folder is touched.
#   tests/installers.test.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
failures=0

# A minimal repo: two root skills, one folder without SKILL.md, one nested Rex skill.
make_repo() {
  local repo="$1"
  mkdir -p "$repo"/{alpha,beta,notes} "$repo"/rex/{skills/rex-loop,config/scripts}
  touch "$repo"/alpha/SKILL.md "$repo"/beta/SKILL.md "$repo"/rex/skills/rex-loop/SKILL.md "$repo"/rex/config/init.lua
  cp "$ROOT/sync-skills.sh" "$repo/"
  cp "$ROOT/rex/install.sh" "$repo/rex/"
}

setup() {
  T="$(cd "$(mktemp -d)" && pwd -P)"
  REPO="$T/repo" HOME_DIR="$T/home" DEST="$T/home/.claude/skills"
  make_repo "$REPO"
  mkdir -p "$DEST"
}

sync() { HOME="$HOME_DIR" "$@" "$REPO/sync-skills.sh" >"$T/out" 2>&1; }

check() {
  local name="$1"; shift
  if "$@"; then echo "ok   $name"; else echo "FAIL $name"; sed 's/^/     /' "$T/out" 2>/dev/null; failures=$((failures+1)); fi
}

links_to() { [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]; }

# --- sync-skills.sh ---

setup; sync
check "fresh install links root skills" links_to "$DEST/alpha" "$REPO/alpha"
check "fresh install links nested Rex skills" links_to "$DEST/rex-loop" "$REPO/rex/skills/rex-loop"
check "folders without SKILL.md are not linked" test ! -e "$DEST/notes"
sync
check "a repeat run changes nothing" grep -q "0 added, 0 refreshed, 3 unchanged, 0 skipped, 0 pruned" "$T/out"

setup; mkdir "$DEST/alpha"; touch "$DEST/alpha/mine"; sync
check "a real folder at the destination is left alone" test -f "$DEST/alpha/mine" -a ! -L "$DEST/alpha"

setup; mkdir "$T/other-alpha"; ln -s "$T/other-alpha" "$DEST/alpha"; sync
check "a working link owned elsewhere is kept" links_to "$DEST/alpha" "$T/other-alpha"
check "and reported as skipped" grep -q "1 skipped" "$T/out"

setup; ln -s "$REPO" "$HOME_DIR/linked"
check "a destination inside the repo is refused" bash -c "! CLAUDE_SKILLS='$HOME_DIR/linked' '$REPO/sync-skills.sh' >'$T/out' 2>&1"
check "and nothing is written into the repo" test ! -e "$REPO/rex-loop"

setup; (cd "$T" && HOME="$HOME_DIR" SKILLS_REPO=./repo ./repo/sync-skills.sh >"$T/out" 2>&1)
check "a relative SKILLS_REPO gives absolute, working links" links_to "$DEST/alpha" "$REPO/alpha"

setup; sync; rm "$REPO/beta/SKILL.md"; sync
check "a skill whose SKILL.md was removed is pruned" test ! -L "$DEST/beta"
check "other skills survive the prune" links_to "$DEST/alpha" "$REPO/alpha"

setup; ln -s "$T/gone" "$DEST/stranger"; sync
check "a dangling link owned elsewhere is not pruned" test -L "$DEST/stranger"

setup; ln -s "$REPO/sync-skills.sh" "$T/sync-link"; HOME="$HOME_DIR" "$T/sync-link" >"$T/out" 2>&1
check "running through a symlink finds the repo" links_to "$DEST/alpha" "$REPO/alpha"

setup; sync; mv "$REPO" "$T/moved"; REPO="$T/moved"; sync
check "after the repo moves, links follow it" links_to "$DEST/alpha" "$T/moved/alpha"
check "including nested Rex skills" links_to "$DEST/rex-loop" "$T/moved/rex/skills/rex-loop"

# --- rex/install.sh ---

rex_install() { HOME="$HOME_DIR" XDG_CONFIG_HOME= "$REPO/rex/install.sh" >"$T/out" 2>&1; }

setup; mkdir -p "$HOME_DIR/.agents/skills"; rex_install
check "rex install links config" links_to "$HOME_DIR/.config/rex/init.lua" "$REPO/rex/config/init.lua"
check "rex install links Rex skills for each agent" links_to "$HOME_DIR/.agents/skills/rex-loop" "$REPO/rex/skills/rex-loop"

setup; mkdir -p "$HOME_DIR/.codex"; ln -s "$REPO" "$HOME_DIR/.codex/skills"; rex_install
check "rex install skips a skills folder that is the repo" test ! -e "$REPO/rex-loop"

setup; mkdir "$T/other"; ln -s "$T/other" "$DEST/rex-loop"; rex_install
check "rex install keeps a skill link owned elsewhere" links_to "$DEST/rex-loop" "$T/other"
check "and leaves no backup in the skills folder" bash -c "! ls '$DEST' | grep -q bak"

echo
if [ "$failures" -eq 0 ]; then echo "All tests passed"; else echo "$failures failed"; exit 1; fi
