---
name: ios-onboard
description: Onboard an iOS repository for AI coding agents. Analyzes project structure, dependencies, architecture, and generates a lean CLAUDE.md plus .claude/rules/ files through interactive verification
argument-hint: "[optional: path to iOS project root, defaults to current directory]"
---

# iOS Repository Onboarding

Onboard an iOS project. Generates a root `CLAUDE.md` (under 200 lines) plus topic-specific `.claude/rules/` files with path scoping, per official Claude Code memory guidelines.

## Pre-flight Checks

Before starting, verify:

1. **Is this an iOS project?** Check for `.xcodeproj`, `.xcworkspace`, or `Package.swift` in the current directory (or the path provided in `$ARGUMENTS`).
   - For `Package.swift`: read the file and confirm it declares at least one `.iOS(` entry in its `platforms` array. If none found, treat it as non-iOS.
   - If no qualifying file is found:
     ```
     I don't see an iOS project in this directory. Please run this command from your iOS project root, or pass the path: /ios-onboarder:ios-onboard /path/to/project
     ```
     Then stop.

2. **Git status:** Check for uncommitted changes. If any exist, show exactly this message and proceed:
   ```
   You have uncommitted changes. This command only writes CLAUDE.md and .claude/rules/. Your source code will not be modified.
   ```

## Execution

Invoke the `ios-onboarder` skill to run the full 8-phase workflow:

1. Load templates from `assets/templates/` (root CLAUDE.md + rules files)
2. Run parallel repository analysis (structure, dependencies, architecture)
3. Generate drafts from findings, omitting rules files with no detected conventions
4. Interview the user to verify findings and fill gaps
5. Resolve conflicts with any existing CLAUDE.md or .claude/rules/ files
6. Write the final files: CLAUDE.md at repo root, rules in .claude/rules/
7. Suggest relevant external Agent Skills for the detected stack
8. Optionally translate the output into other agents' formats (Cursor, AGENTS.md); or run `/ios-onboarder:ios-translate` later

## Working Directory

If `$ARGUMENTS` contains a path, use that as the project root. Otherwise, use the current working directory.