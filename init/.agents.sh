#!/usr/bin/env bash
set -e

DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
mkdir -p "$HOME/.claude" "$HOME/.codex" "$HOME/.agents/skills"

link_shared() {
    [ "$1" -ef "$2" ] && return 0
    if [ -e "$2" ] || [ -L "$2" ]; then
        echo "Keeping existing $2" >&2
        return 0
    fi
    ln -s "$1" "$2"
}

link_shared "$DIR/misc/.claude.md" "$HOME/.claude/CLAUDE.md"
link_shared "$DIR/misc/.claude.md" "$HOME/.codex/AGENTS.md"

claude="$HOME/.claude/skills"
[ -e "$claude" ] || link_shared "$DIR/skills" "$claude"
for skill in "$DIR"/skills/*; do
    [ -f "$skill/SKILL.md" ] || continue
    link_shared "$skill" "$HOME/.agents/skills/${skill##*/}"
    if [ -d "$claude" ] && [ ! -L "$claude" ]; then
        link_shared "$skill" "$claude/${skill##*/}"
    fi
done

# Drop links to skills that were removed from the repo.
for link in "$HOME"/.agents/skills/* "$claude"/*; do
    [ -L "$link" ] && [ ! -e "$link" ] || continue
    case "$(readlink "$link")" in "$DIR"/skills/*) unlink "$link" ;; esac
done

# claude status line (merged, settings.json is also written by claude and managed tooling)
settings="$HOME/.claude/settings.json"
[ -f "$settings" ] || echo '{}' > "$settings"
jq --arg cmd "$DIR/misc/claude-statusline.sh" '.statusLine = {type: "command", command: $cmd}' \
    "$settings" > "$settings.tmp" && mv "$settings.tmp" "$settings"
