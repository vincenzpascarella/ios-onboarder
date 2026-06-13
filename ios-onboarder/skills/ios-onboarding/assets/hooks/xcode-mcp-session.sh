#!/bin/bash
# xcode-mcp-session.sh — SessionStart hook
# Dynamically loads the Xcode MCP tools rule into .claude/rules/ only when
# the Xcode MCP server is available. Saves ~50 context tokens per session
# when MCP is not in use.
#
# Fires on: startup, resume

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"
SOURCE="$PROJECT_DIR/.claude/xcode-mcp-tools.md"
TARGET="$PROJECT_DIR/.claude/rules/xcode-mcp-tools.md"

# Check if Xcode MCP server is available
xcode_configured=false

# 1. Check JSON config files for a user-defined "xcode" MCP server
for config in "$PROJECT_DIR/.mcp.json" "$PROJECT_DIR/.claude.json" "$PROJECT_DIR/.claude/settings.json" "$PROJECT_DIR/.claude/settings.local.json"; do
  if [ -f "$config" ] && jq -e '.. | .xcode? // empty' "$config" >/dev/null 2>&1; then
    xcode_configured=true
    break
  fi
done

# 2. Check for Xcode's built-in MCP bridge (Xcode 26+)
if [ "$xcode_configured" = false ]; then
  XCODE_DEV=$(xcode-select -p 2>/dev/null)
  if [ -n "$XCODE_DEV" ] && [ -x "$XCODE_DEV/usr/bin/mcpbridge" ]; then
    xcode_configured=true
  fi
fi

if [ "$xcode_configured" = true ] && [ -f "$SOURCE" ]; then
  mkdir -p "$(dirname "$TARGET")"
  cp "$SOURCE" "$TARGET"
elif [ -f "$TARGET" ]; then
  rm "$TARGET"
fi

exit 0
