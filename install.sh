#!/bin/sh
# Install the sidequest skill into ~/.claude.
#
# Usage:
#   ./install.sh          # copy files (default, good for most users)
#   ./install.sh --link   # symlink files back to this repo (good for maintainers/dev)
#
# In both modes, any existing files at the target paths are backed up with a
# .bak-<timestamp> suffix before being replaced.

set -e

MODE="copy"
if [ "$1" = "--link" ]; then
  MODE="link"
elif [ -n "$1" ]; then
  echo "Usage: $0 [--link]" >&2
  exit 1
fi

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SKILL_TARGET="$CLAUDE_DIR/skills/sidequest"
AGENT_TARGET="$CLAUDE_DIR/agents/sidequest-worker.md"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

mkdir -p "$CLAUDE_DIR/skills" "$CLAUDE_DIR/agents"

backup_if_exists() {
  path="$1"
  if [ -e "$path" ] || [ -L "$path" ]; then
    backup="${path}.bak-${TIMESTAMP}"
    echo "  backing up existing $path -> $backup"
    mv "$path" "$backup"
  fi
}

echo "Installing sidequest (mode: $MODE)"

# Skill
backup_if_exists "$SKILL_TARGET"
if [ "$MODE" = "link" ]; then
  ln -s "$REPO_DIR/skill" "$SKILL_TARGET"
  echo "  linked $SKILL_TARGET -> $REPO_DIR/skill"
else
  mkdir -p "$SKILL_TARGET"
  cp "$REPO_DIR/skill/SKILL.md" "$SKILL_TARGET/SKILL.md"
  echo "  copied $REPO_DIR/skill/SKILL.md -> $SKILL_TARGET/SKILL.md"
fi

# Agent
backup_if_exists "$AGENT_TARGET"
if [ "$MODE" = "link" ]; then
  ln -s "$REPO_DIR/agents/sidequest-worker.md" "$AGENT_TARGET"
  echo "  linked $AGENT_TARGET -> $REPO_DIR/agents/sidequest-worker.md"
else
  cp "$REPO_DIR/agents/sidequest-worker.md" "$AGENT_TARGET"
  echo "  copied $REPO_DIR/agents/sidequest-worker.md -> $AGENT_TARGET"
fi

cat <<EOF

----------------------------------------------------------------------
Files installed. One more step: merge the permission patterns into
~/.claude/settings.json under permissions.allow.

Patterns to add (also in permissions.json):

EOF

cat "$REPO_DIR/permissions.json"

cat <<EOF

Then RESTART Claude Code so the new settings take effect.
----------------------------------------------------------------------
EOF
