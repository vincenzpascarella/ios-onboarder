#!/bin/bash
# xcode-mcp-guard.sh — PreToolUse hook
# Blocks xcodebuild shell commands when the Xcode MCP server is available.
#
# Install: copy to .claude/hooks/ and add to .claude/settings.json:
#   {
#     "hooks": {
#       "PreToolUse": [{
#         "matcher": "Bash",
#         "hooks": [{
#           "type": "command",
#           "command": "$CLAUDE_PROJECT_DIR/.claude/hooks/xcode-mcp-guard.sh"
#         }]
#       }]
#     }
#   }

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // ""')

# Only intercept xcodebuild build/test commands
if ! echo "$COMMAND" | grep -qE '^xcodebuild (build|test)'; then
  exit 0
fi

# Check if Xcode MCP server is available
MCP_CONFIGURED=false

# 1. Check JSON config files for a user-defined "xcode" MCP server
for CONFIG_FILE in ".mcp.json" ".claude.json" ".claude/settings.json" ".claude/settings.local.json"; do
  if [ -f "$CONFIG_FILE" ] && jq -e '.. | .xcode? // empty' "$CONFIG_FILE" >/dev/null 2>&1; then
    MCP_CONFIGURED=true
    break
  fi
done

# 2. Check for Xcode's built-in MCP bridge (Xcode 26+)
if [ "$MCP_CONFIGURED" = false ]; then
  XCODE_DEV=$(xcode-select -p 2>/dev/null)
  if [ -n "$XCODE_DEV" ] && [ -x "$XCODE_DEV/usr/bin/mcpbridge" ]; then
    MCP_CONFIGURED=true
  fi
fi

if [ "$MCP_CONFIGURED" = false ]; then
  exit 0
fi

# MCP is available — block xcodebuild and suggest MCP tool
jq -n '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: "Xcode MCP server is available. Use BuildProject instead of xcodebuild build, RunSomeTests/RunAllTests instead of xcodebuild test. Shell commands bypass Xcode project configuration (schemes, signing, test plans)."
  }
}'
