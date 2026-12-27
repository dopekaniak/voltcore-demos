#!/usr/bin/env bash
# Installs the open-source tools and Claude Code skills in the AI stack.
#   ./scripts/install_ai_stack.sh                     install everything
#   ./scripts/install_ai_stack.sh camoufox OmniRoute  install only these
#   ./scripts/install_ai_stack.sh --list              show available names
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPOS="$ROOT/repos"

# name|git URL|what it is
TOOLS="claude-ads|https://github.com/AgriciDaniel/claude-ads.git|paid media audit skill for Meta, Google, TikTok
OmniRoute|https://github.com/diegosouzapw/OmniRoute.git|local API proxy across AI providers
camoufox|https://github.com/daijro/camoufox.git|anti-detect browser for scrapers
agentic-inbox|https://github.com/cloudflare/agentic-inbox.git|self-hosted Cloudflare AI email client
LibreChat|https://github.com/LibreChat-AI/LibreChat.git|multi-model AI chat and MCP interface
Open-Generative-AI|https://github.com/Anil-matcha/Open-Generative-AI.git|self-hosted image/video studio
FinceptTerminal|https://github.com/Fincept-Corporation/FinceptTerminal.git|market terminal and quant research
reverse-api-engineer|https://github.com/kalil0321/reverse-api-engineer.git|turns a website's traffic into an API client"

list_tools() {
  echo "hyperframes - HTML-to-MP4 video skill (installed with npx)"
  echo "$TOOLS" | while IFS='|' read -r name _ about; do echo "$name - $about"; done
}

install_tool() {
  local want="$1" url
  if [ "$want" = hyperframes ]; then
    npx skills add heygen-com/hyperframes </dev/null || echo "Run 'npx skills add heygen-com/hyperframes' manually."
    return
  fi
  url="$(echo "$TOOLS" | awk -F'|' -v n="$want" '$1 == n { print $2 }')"
  if [ -d "$REPOS/$want" ]; then
    echo "skip   $want (already in repos/)"
  else
    git clone --depth 1 "$url" "$REPOS/$want"
  fi
  if [ "$want" = claude-ads ]; then
    echo "Inside Claude Code you can also run:"
    echo "  /plugin marketplace add agricidaniel/claude-ads"
    echo "  /plugin install claude-ads@ai-marketing-hub-claude-ads"
  fi
}

if [ "${1:-}" = "--list" ]; then
  list_tools
  exit 0
fi

ALL="hyperframes $(echo "$TOOLS" | cut -d'|' -f1 | tr '\n' ' ')"
if [ $# -eq 0 ]; then
  # Tool names contain no spaces, so splitting here is intended.
  # shellcheck disable=SC2086
  set -- $ALL
fi

# Check every name before installing anything.
for name in "$@"; do
  case " $ALL " in
    *" $name "*) ;;
    *) echo "Unknown tool: $name (see --list)" >&2; exit 1 ;;
  esac
done

mkdir -p "$REPOS"
for name in "$@"; do install_tool "$name"; done
echo "Done. Cloned tools are in repos/."
