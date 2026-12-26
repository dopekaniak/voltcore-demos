#!/usr/bin/env bash
# Sets up the voltcore-stack plugins and their companion apps.
#   ./scripts/install_video_stack.sh                    default plugins + Agent Reach + Sellbird
#   ./scripts/install_video_stack.sh strix freellmapi   the same, plus the named extras
# Needs: claude, git, python3, uv (https://docs.astral.sh/uv/). Strix scans also need Docker and an LLM key.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p repos

# Clone a repository at one reviewed commit into repos/<name>.
fetch_pinned() {
  local name="$1" repo="$2" sha="$3" dir="repos/$1"
  if [ "$(git -C "$dir" rev-parse HEAD 2>/dev/null)" = "$sha" ] && [ -d "$dir/.git" ]; then return; fi
  if [ -e "$dir" ]; then echo "repos/$name exists at another version; move it away and rerun." >&2; exit 1; fi
  git init -q "$dir"
  git -C "$dir" remote add origin "https://github.com/$repo"
  git -C "$dir" fetch -q --depth 1 origin "$sha"
  git -C "$dir" checkout -q FETCH_HEAD
}

echo "== Plugins"
# Installing turns a plugin on, so only the ones already on in settings.json are installed here.
enabled="$(python3 -c 'import json; print("\n".join(k for k, v in json.load(open(".claude/settings.json"))["enabledPlugins"].items() if v))')"
claude plugin marketplace add ./ </dev/null
for id in $enabled; do claude plugin install "$id" --scope project </dev/null; done

echo "== geo-seo helper files"
# geo-seo's agents look for these under ~/.claude/skills/geo.
fetch_pinned geo-seo-claude zubair-trabzada/geo-seo-claude 989cae01e8ebbc42a9ec798eb9e7cb423f5ec89c
mkdir -p "$HOME/.claude/skills/geo"
for d in scripts templates schema; do
  [ -e "$HOME/.claude/skills/geo/$d" ] || ln -s "$ROOT/repos/geo-seo-claude/$d" "$HOME/.claude/skills/geo/$d"
done

echo "== Agent Reach"
fetch_pinned agent-reach Panniantong/Agent-Reach af15a76c4a1debb6246e5d99cef1af0535bd56e3
uv tool install -q ./repos/agent-reach

echo "== Sellbird"
fetch_pinned sellbird ethanplusai/sellbird b9787e43dd06f75fb000b42aab8cd611fd93abb4
uv tool install -q ./repos/sellbird
echo "Run 'sellbird setup' to connect a mailbox. Leave autopilot off."

for extra in "$@"; do
  case "$extra" in
    strix)
      echo "== Strix"
      fetch_pinned strix usestrix/strix 1435efc26a73d0fcf7f8f2e572c610980716d71d
      uv tool install -q --python 3.13 ./repos/strix
      ;;
    freellmapi)
      echo "== FreeLLMAPI"
      fetch_pinned freellmapi tashfeenahmed/freellmapi cba628f2630a9e99775bc6240f0ef9c7b7cda969
      echo "Downloaded only. Start it by following repos/freellmapi/docs/en/install/01-install.md."
      echo "It answers with other models, not Claude, so do not point Claude Code at it."
      ;;
    *) echo "Unknown extra: $extra (use strix or freellmapi)" >&2; exit 1 ;;
  esac
done
echo "Done. Start a new Claude Code session, or run /reload-plugins."
