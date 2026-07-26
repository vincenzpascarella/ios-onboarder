---
name: ios-translate
description: Translate an existing iOS onboarding (CLAUDE.md + .claude/rules/) into another AI agent's format (Cursor .mdc, or AGENTS.md for Codex/Gemini/Kimi).
argument-hint: "[optional: target agents, e.g. cursor, codex, gemini, all]"
---

# Translate iOS Onboarding to Other Agents

Convert an existing Claude Code onboarding into other agents' native formats. This is a thin convenience wrapper: agents without command support can trigger the same behavior by asking the `ios-onboarder` skill in natural language (e.g. "translate my CLAUDE.md to Cursor").

## Pre-flight Checks

1. **Is there something to translate?** Check for a `CLAUDE.md` at the repository root (or the path in `$ARGUMENTS` if it is a path).
   - If none is found:
     ```
     I don't see a CLAUDE.md to translate. Run /ios-onboarder:ios-onboard first to generate one, or run this from a repo that already has one.
     ```
     Then stop.

## Execution

Invoke the `ios-onboarder` skill in **translate-only mode**: skip Phases 1 to 7 and run **Phase 8 only**, treating the existing `CLAUDE.md` + `.claude/rules/` as the canonical source.

- If `$ARGUMENTS` names target agents (e.g. `cursor`, `codex`, `gemini`, `kimi`, `all`), pass them straight through as the selected targets and skip the target question.
- Otherwise, let Phase 8 ask which agents to generate for.

Existing target files (`AGENTS.md`, `.cursor/rules/*`, etc.) are never silently overwritten; Phase 8 runs conflict resolution first.
