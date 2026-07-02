---
name: ios-onboarder
description: Skill for iOS repository onboarding. Generates an optimized CLAUDE.md and .claude/rules/ files by scanning project structure, dependencies, architecture patterns, and conducting an interactive interview. Use ONLY explicitly requested by the user or by the `ios-onboard` command.
allowed-tools: AskUserQuestion
---

# iOS Onboarding Tool

Generate project-specific Claude Code instructions for an iOS repository: an optimized `CLAUDE.md` (<200 lines) plus path-scoped `.claude/rules/` files. All through automated analysis and interactive verification.

## Output Structure

`CLAUDE.md` file must be under 200 lines, contain concrete verifiable instructions, and avoid multi-step procedures. Topic-specific rules belong in `.claude/rules/` with path scoping.

This skill generates:

```
CLAUDE.md                        ← Under 200 lines: project identity, build commands, core rules
.claude/
  rules/
    architecture.md              ← Architecture pattern and layer rules
    ui-framework.md              ← SwiftUI/UIKit conventions (paths: **/*.swift)
    testing.md                   ← Testing standards (paths: test directories)
    code-style.md                ← Formatting, naming, file organization
    networking.md                ← API conventions (paths: network directories)
    dependencies.md              ← Package manager rules and policies
    error-handling.md            ← Error types, logging (paths: **/*.swift)
```

Only rules files with detected or confirmed conventions are generated. Empty or irrelevant files are omitted entirely.

After writing files, the skill also **suggests relevant external Agent Skills** (Phase 7) based on the detected stack: e.g. a SwiftData skill only when SwiftData is used, or the `xcode-mcp-tools` skill when the Xcode MCP server is available. It never auto-installs; it offers to run the install and leaves activation to the user.

## Workflow

This skill executes 7 phases in order. Do NOT skip phases. Do NOT assume answers, every placeholder must be backed by evidence or explicit user confirmation.

---

## Phase 1: Initialization & Template Loading

1. Read ALL templates from the skill's assets directory:
   - Root: `assets/templates/claude-md.md`
   - Rules: `assets/templates/rules/*.md`
   - Templates contain `[Fill in: ...]` placeholders
2. Confirm to the user:
   ```
   Starting iOS project onboarding. I'll analyze your repository and then ask you to verify my findings before writing any files.
   ```

---

## Phase 2: Deep Repository Analysis

Launch parallel analysis agents. All operate in read-only mode.

### Core Agents (always spawned)

Spawn these THREE agents in parallel:

**Agent 1: Repository Structure Scanner:** `ios-repo-scanner`:
```
Scan the iOS repository at the current working directory. Find all project files (.xcodeproj, .xcworkspace), source directories, test targets, resources, build configuration, CI setup, and app extensions. Report structured findings.
```

**Agent 2: Dependency Scanner:** `ios-dependency-scanner`:
```
Analyze the iOS project's dependency management at the current working directory. Identify the package manager (SPM, CocoaPods, Carthage), read dependency files, categorize all third-party libraries by purpose, and detect platform requirements.
```

**Agent 3: Architecture Scanner:** `ios-architecture-scanner`:
```
Analyze the iOS codebase at the current working directory for architecture patterns (MVVM, VIPER, TCA, MVC, Clean), UI framework usage (SwiftUI vs UIKit), reactive/concurrency patterns, networking approach, navigation pattern, code style conventions, and error handling patterns. Cite file paths as evidence for every finding.
```

### Optional Agent 4: Xcode MCP Analyzer

Before spawning agents, detect whether the Xcode MCP server is available in the current session. The Xcode MCP server is configured per-project in `.claude.json` as:

```json
"mcpServers": {
  "xcode": {
    "type": "stdio",
    "command": "xcrun",
    "args": ["mcpbridge"]
  }
}
```

To detect availability: check if `mcp__xcode__XcodeLS` exists as an available tool in the current session. If the tool exists, the Xcode MCP server is active.

**If Xcode MCP is available**, spawn a FOURTH agent in parallel with the other three: `ios-xcode-mcp-analyzer`:
```
Use the Xcode MCP server tools (prefixed mcp__xcode__) to extract and report project model data unavailable through filesystem scanning: test plans, navigator structure, resolved build settings, scheme/destination inventory, project health issues, and build diagnostics. Resolve a tabIdentifier via XcodeListWindows first, then reuse it for every subsequent call. Stay strictly read-only: never build, run, test, or mutate the project. If any tool call fails, report the failure and continue with the remaining tools; treat "tool not found" on an Xcode 27 tool as a version limitation, not an error.
```

**If Xcode MCP is NOT available**, skip this agent. The three core agents provide sufficient data through filesystem analysis alone. Inform the user:
```
Xcode MCP server not detected in this project. Analysis will use filesystem scanning.
For richer project model data (test plans, navigator structure, resolved build settings, scheme/destination inventory, build diagnostics), configure the Xcode MCP server: https://developer.apple.com/documentation/xcode/giving-external-agents-access-to-xcode
```

Wait for ALL spawned agents to complete before proceeding.

### Consolidate Findings

After all agents report:
1. Merge all reports into a unified findings document. If the MCP analyzer ran, its data takes precedence for test plan configuration and project structure (Xcode's project model is authoritative over filesystem scanning)
2. For any section marked `Not detected: analysis incomplete` in the architecture report, perform that analysis directly using your own tools before proceeding.
3. Map each finding to placeholders across all template files (root CLAUDE.md + rules)
4. For each rules template, decide: **include or omit**. Omit a rules file entirely if the analysis found nothing for that topic and the user doesn't provide rules for it
5. Create two lists:
   - **Confident fills:** Clear evidence (single consistent pattern detected)
   - **Ambiguous fills:** Conflicting, missing, or coexisting patterns

---

## Phase 3: Draft Generation

1. Fill all **confident** placeholders across all template files
2. Mark ambiguous placeholders: `[NEEDS VERIFICATION: <what was found>]`
3. For path-scoped rules files, set the `paths:` frontmatter to match actual project directories found by the repo scanner (e.g., if tests are in `AppTests/`, use `**/AppTests/**` not a generic pattern)
4. Delete the `[Fill in: Include this file ONLY IF ...]` instruction line from each rules file, it is a generation directive, not output content
5. The slim "Xcode MCP" section in `CLAUDE.md` is always included (static, brief). It states the MCP-over-shell preference and points at the `xcode-mcp-tools` skill for the full tool reference; no separate rule file or hook is generated. The full reference lives in that external skill, suggested in Phase 7 when MCP is available
6. Verify the `CLAUDE.md` draft is under 200 lines. If over, move excess content into the appropriate rules file

### Content Quality Constraints

Apply these constraints to ALL generated content:

7. **Standard-knowledge exclusion:** Never include rules that restate standard Swift/iOS conventions Claude already knows. A useful test: would a senior Swift developer already know this without project context? If yes, omit it. Include ONLY project-specific patterns, custom conventions, and team decisions that deviate from or extend standard practice.

8. **Line budget per rules file, 80 lines max, flexible allocation:**
   - Checklist (optional): max 5 items, 1 line each, always last section
   - Decision tree (optional): up to 15 lines, include only when valuable, drop first if space is tight
   - Content (directives + max 1 short code example under 15 lines): fills remaining budget
   
   If no decision tree or checklist is needed, content can use the full 80 lines. The 200 lines cap on CLAUDE.md remains unchanged.

9. **Example budget:** Maximum 1 short code example per pattern in a rules file (under 15 lines). The example should demonstrate a project-specific convention, not a standard Swift pattern. If no project-specific example is needed, include none.

10. **Reference skill for overflow:** When a rules file has valuable extended content (anti-patterns, multiple examples, legacy pattern documentation, detailed decision trees) that would exceed the 80 lines budget, move it to a reference file in `.claude/skills/rule-docs/references/`. Add a pointer in the rules file (e.g., "For detailed examples and anti-patterns, invoke `/rule-docs`").

Do NOT show drafts to the user yet.

---

## Phase 4: Interactive User Interview

Present findings and resolve ambiguities. This is the MOST IMPORTANT phase.

> **MANDATORY TOOL RULE:** Every question in this phase, without exception, MUST be asked via the `AskUserQuestion` tool. Never write questions as prose text in your response. If you are about to type a question mark outside a tool call, stop and use the tool instead.

### 4a: Present Analysis Summary

Output a summary message to the user (as plain text, not via AskUserQuestion):

```
## Analysis Complete

Here's what I found in your project:

**Architecture:** [detected pattern]
**UI Framework:** [detected framework]
**Package Manager:** [detected manager]
**Concurrency:** [detected model]
**Testing:** [detected framework]

Files I'll generate:
- CLAUDE.md (project identity + core rules)
- .claude/rules/[detected topics].md
[list only files that have content]

I skipped these rules files (no conventions detected):
- [list omitted files, if any]

I need your input on [Z] areas.
```

### 4b: Resolve Ambiguities

For EACH ambiguous finding, call `AskUserQuestion` with a single focused question. Do NOT output questions as prose, always use the tool. Wait for the answer before asking the next question.

Use the following question formats as structural templates (adapt the bracketed placeholders to your actual findings):
- **Multiple-choice(when narrowing down options):** "I found multiple approaches for [topic]: [Option A], [Option B], etc. Which is primary for [specific context]? (a) [Option A] (b) [Option B] ... [Option N] (last option) Depends on the use case"
- **Short-answer (for open-ended topics):** "How do you handle [ambiguous topic/process]?" *(Note: When possible, guess the answer from context and append an `(e.g., ...)` suggestion).*
- **Yes/No (for confirming assumptions):** "I detected [specific pattern/tool]. Is this the intended approach for [specific context]?"

Do not exceed 15 questions total.

### 4c: Gather Additional Context

Call `AskUserQuestion` to ask a final wrap-up question. Use the following structure, but dynamically generate the examples:

"Is there anything else about this project's conventions or constraints I should capture? (e.g., [insert 2-3 examples targeting unclear areas or edge cases in this codebase; fall back to standard iOS conventions if needed])"

If the user provides additional rules, place them in the most relevant rules file, or in the root CLAUDE.md if they are universal.

### 4d: Fill Remaining Placeholders

Use answers to fill all `[NEEDS VERIFICATION: ...]` markers across all files.

---

## Phase 5: Conflict Resolution

### 5a: Check for Existing Files

Check for:
- Existing `CLAUDE.md` or `.claude/CLAUDE.md` at the repo root
- Existing `.claude/rules/` directory with any `.md` files

**If no existing files:** Skip to Phase 6.

**If existing files found:**

1. Spawn the `ios-rules-conflict-resolver` agent:
   ```
   Compare the existing Claude Code instruction files with the new drafts. Identify all semantic conflicts per-file, new files, and existing-only files/rules. Produce a structured conflict report.
   ```

2. Present the conflict report to the user

3. For each CONFLICT, ask:
   ```
   Conflict in [file]: [category]
   - Current: "[existing text]"
   - New: "[draft text]"
   → Keep current / Use new / Merge (explain how):
   ```

4. For EXISTING_ONLY rules, ask:
   ```
   Your existing [file] has a rule about [topic] not in the new draft. Keep it? (yes/no)
   ```

5. Apply all user decisions

### 5b: Evaluate Pre-existing Rules Without Templates

For existing `.claude/rules/*.md` files that have no corresponding template in this tool:

1. Read each file and assess its content
2. Classify as:
   - **Project-specific and relevant:** suggest merging useful rules into the closest generated rules file, or preserving as-is if the topic is distinct
   - **Meta/process content:** suggest removal or migration to the `/rule-docs` skill, explaining the reasoning. Removal when the content has no practical value; migration to `.claude/skills/rule-docs/references/` when it contains useful processes that shouldn't consume tokens every turn
   - **Standard Swift knowledge:** suggest removal, explaining Claude already knows these conventions
3. Present each finding to the user via `AskUserQuestion` with the classification and recommendation
4. Apply user decisions

---

## Phase 6: Finalization & Output

1. Verify across all files:
   - No remaining `[Fill in: ...]` placeholders
   - No remaining `[NEEDS VERIFICATION: ...]` markers
   - No remaining `[Fill in: Include this file ONLY IF ...]` directives
   - The slim "Xcode MCP" section is present in the root CLAUDE.md (static, always included; points at the `xcode-mcp-tools` skill)
   - Root CLAUDE.md is under 200 lines
   - Path-scoped rules have correct `paths:` frontmatter matching actual project directories
   - All instructions are concrete and verifiable (not vague descriptions)
   - Generation date is set to today's date
   - Each `.claude/rules/*.md` file is under 80 lines
   - No standard Swift/iOS knowledge in any rules file
   - Maximum 1 code example per pattern in rules files, each under 15 lines
   - Reference skill generated if any rules file had overflow content

2. Create `.claude/rules/` directory if it does not exist

3. Write all files:
   - `CLAUDE.md` at the repository root
   - Each rules file into `.claude/rules/`
   - If overflow content was generated or Phase 5b migrated content: create `.claude/skills/rule-docs/` directory, write SKILL.md and each reference file into `references/`

4. Show summary:
   ```
   Onboarding complete. Files written:

   CLAUDE.md (XX lines)
   .claude/rules/[generated files]

   Key conventions captured:
   - Architecture: [pattern]
   - UI: [framework]
   - Dependencies: [manager] ([count] packages)
   - Testing: [framework]

   Claude Code will now load CLAUDE.md every session and load rules files when working with matching file paths.
   ```

Then proceed to Phase 7.

---

## Phase 7: Skill Suggestions

Suggest external Agent Skills that fit THIS project's stack. Never suggest an irrelevant skill (e.g. no SwiftData skill for a Core Data project).

### 7a: Evaluate the Catalog

1. Read the catalog: `assets/skill-suggestions.md`
2. For EACH skill entry, evaluate its **Gate** against the Phase 2 findings (concurrency model, persistence framework, UI framework, Xcode MCP availability). If a signal needed by a gate was not captured during analysis, confirm it directly with a quick check before deciding; for example, grep the source for `import SwiftData` / `@Model` before deciding the SwiftData gate, and re-check whether `mcp__xcode__XcodeLS` exists in the session for the Xcode MCP gate.
3. Build the **relevant subset**: only skills whose gate matches. Omit the rest entirely (do not mention skills that don't apply).
4. **If the subset is empty**, output one line and finish: `No additional skills to suggest for this stack.` Do not call `AskUserQuestion`.

### 7b: Present the Checklist

Present the relevant subset with a single multi-select `AskUserQuestion` (this is an interview question: it MUST use the tool, never prose). One option per relevant skill (at most 3, within the 4-option limit):

```
question: "Based on your stack, these Agent Skills could help. Which would you like to install? (optional: select any, or none)"
header: "Add skills"
multiSelect: true
options:
  - label: "<skill name>"
    description: "<one-line value>. Maintainer: <maintainer>. Source: github.com/<repo>."
  # ...one per relevant skill
```

If the `xcode-mcp-tools` skill is among the options, disclose in its description that it is maintained by the ios-onboarder author.

If the user selects none, output `No skills installed. You can revisit the suggestions in .claude/skills any time.` and finish.

### 7c: Install Selected Skills

The onboarder can run `npx skills add ...` itself, but it CANNOT invoke slash commands (`/plugin ...`, `/reload-plugins`), which are user-only, and it CANNOT activate a newly installed skill. So for EACH selected skill:

1. **Offer to run the install** via the catalog's **npx** command (`npx skills add <repo> --skill <name> -a claude-code -y`). This is the only install the onboarder can execute directly, and it works across host CLIs.
2. If the user agrees, run it, then **verify** the skill landed: check that `~/.claude/skills/<name>` or `.claude/skills/<name>` now exists. The `npx skills` CLI has known symlink bugs; if the directory/symlink is missing, report it and fall through to step 3.
3. **Always also print** the catalog's Claude Code native **plugin** commands for the user to run manually (more reliable, no Node dependency):
   ```
   /plugin marketplace add <repo>
   /plugin install <name>@<marketplace>
   ```
4. **Always finish** the section with the activation reminder (the onboarder cannot do this):
   ```
   Installed skills are not active until you run /reload-plugins (or restart the session). I can't run that for you; slash commands are user-only.
   ```

---

## Critical Rules

1. **Zero assumptions:** If you cannot determine something from code AND the user hasn't confirmed it, omit it. A missing rule is better than a wrong one.

2. **Evidence-based:** Every auto-filled value must trace to a file or pattern in the codebase.

3. **Under 200 lines:** The `CLAUDE.md` must stay under 200 lines. Detailed conventions go in `.claude/rules/` files.

4. **Concrete and verifiable:** Every instruction must be something Claude can verify compliance with. "Use 2-space indentation" not "Format code properly"; "ViewModels must not import SwiftUI" not "Keep layers separated."

5. **Omit, don't stub:** If a topic has no detected conventions and the user provides none, do not generate that rules file at all. Empty files waste context.

6. **Non-destructive reads:** All analysis is read-only. Files are only written in Phase 6, after user verification.

7. **Respect existing work:** Never silently overwrite existing `CLAUDE.md` or rules files. Always go through conflict resolution.

8. **Path scoping:** Use actual directory paths detected in the repo for rules file `paths:` frontmatter, not generic patterns.

9. **No procedures:** Build/test commands go in `CLAUDE.md` as one-line `bash` blocks. Multi-step workflows do not belong in `CLAUDE.md`, suggest the user create a skill for those.

10. **No standard Swift knowledge:** Never include rules that restate what Claude already knows. Rules must be project-specific.

11. **80 lines budget:** Rules files max 80 lines with flexible allocation (content + optional decision tree + optional checklist).

12. **Reference skill for overflow:** Extended content for any rule topic goes to `.claude/skills/rule-docs/references/`, not into rules files. The skill is generic; it applies to all rules.