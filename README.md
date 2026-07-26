# ios-onboarder

An agent skill that analyzes iOS repositories and generates optimized instruction files for AI coding agents through automated scanning and interactive verification.

## What It Does

When you run `/ios-onboarder:ios-onboard` in an iOS project, the tool:

1. **Scans** your project structure, dependencies, and source code using parallel analysis agents (enhanced with Xcode MCP when available)
2. **Detects** architecture patterns (MVVM, VIPER, TCA, MVC), UI frameworks (SwiftUI/UIKit), dependency managers (SPM/CocoaPods/Carthage), concurrency models (async/await, Combine, RxSwift, completion handlers), and code conventions
3. **Interviews** you to verify findings and fill gaps, never assumes
4. **Merges** with any existing instruction files through semantic conflict resolution
5. **Generates** an optimized root `CLAUDE.md` plus path-scoped `.claude/rules/` files
6. **Suggests** relevant external Agent Skills for your stack (see [Suggested Skills](#suggested-skills))
7. **Translates** the output into other agents' formats on request (see [Translating to Other Agents](#translating-to-other-agents))

### Why Multiple Files?

Per the [official Claude Code memory guidelines](https://code.claude.com/docs/en/memory#write-effective-instructions):

- **CLAUDE.md must be under 200 lines.** Longer files consume more context and reduce adherence.
- **Instructions must be concrete and verifiable.** "Use 2-space indentation" not "Format code properly."
- **Topic-specific rules belong in `.claude/rules/`** with path scoping, so they only load when Claude works with matching files.
- **Multi-step procedures don't belong in CLAUDE.md.** Build commands are one-liners; complex workflows should be skills.

### Output Structure

```
CLAUDE.md                          ← Under 200 lines: project identity, build commands, core rules
.claude/
  rules/
    architecture.md                ← Architecture pattern and layer rules
    ui-framework.md                ← SwiftUI/UIKit conventions (paths: **/*.swift)
    testing.md                     ← Testing standards (paths: test directories)
    code-style.md                  ← Formatting, naming, file organization
    networking.md                  ← API conventions (paths: network directories)
    dependencies.md                ← Package manager rules and policies
    error-handling.md              ← Error types, logging (paths: **/*.swift)
  skills/
    rule-docs/                     ← Optional: generated only when rules overflow 80 lines
      SKILL.md                     ← Navigation hub for all extended reference material
      references/
        [topic]-guide.md           ← On-demand: anti-patterns, legacy docs, extended examples
```

Only rules files with detected or confirmed conventions are generated. Empty topics are omitted entirely.

After writing files, the tool suggests relevant external Agent Skills for your stack (see [Suggested Skills](#suggested-skills)).

### Generated CLAUDE.md Sections

Every generated `CLAUDE.md` follows a consistent structure derived from the project analysis:

| Section | Content |
|---|---|
| **Role** | Positions Claude as a Senior iOS Engineer; sets collaboration tone |
| **Project** | iOS/Swift versions, architecture, UI framework, package manager, concurrency |
| **Glossary** | Domain-specific terms and acronyms (omitted if domain is self-explanatory) |
| **Commands** | Copy-pasteable install, build, test, and lint commands |
| **Architecture** | 2-3 sentence prose description with `@.claude/rules/architecture.md` import |
| **Swift Rules** | Project-specific Swift rules only (standard conventions excluded, Claude already knows them) |
| **UI Rules** | Framework choice, navigation API, layout, and component decomposition rules |
| **New Feature Structure** | Directory layout for new screens |
| **Key Integration Points** | Database, networking, auth, analytics, and testing layers |
| **Key Dependencies** | Third-party library table |
| **Known Pitfalls** | Non-obvious constraints and API quirks discovered during development |
| **Environment** | Schemes, config method, CI, and `CLAUDE.local.md` reminder |
| **Git** | Branch naming, commit format, and PR policy |
| **Workflow** | Pre-coding checks, plan mode areas, definition of done, and safety guardrails |
| **Xcode MCP** | Slim MCP-over-shell preference plus a pointer to the `xcode-mcp-tools` skill for the full reference |

## Installation

### Any agent (universal)

Works with Claude Code, Codex, Cursor, Gemini CLI, Kimi Code, OpenCode, Pi, and [60+ other agents](https://github.com/vercel-labs/skills):

```bash
npx skills add vincenzpascarella/ios-onboarder
```

### Claude Code

#### From GitHub (recommended)

```
/plugin marketplace add vincenzpascarella/ios-onboarder
/plugin install ios-onboarder@ios-onboarder
/reload-plugins
```

#### From a local clone

```
/plugin marketplace add /path/to/ios-onboarder
/plugin install ios-onboarder@ios-onboarder-local
/reload-plugins
```

#### Choose an installation scope

The `/plugin install` command installs to your user scope by default (available across all projects). To install at project scope instead (shared with collaborators via `.claude/settings.json`), use the interactive UI: run `/plugin`, go to the **Discover** tab, select the plugin, and choose **Project scope**.

### OpenCode

Add to your `opencode.json`:

```json
{
  "plugin": ["ios-onboarder@git+https://github.com/vincenzpascarella/ios-onboarder.git"]
}
```

### Other agents

Follow your tool's official documentation on installing Agent Skills. The skill content lives in `ios-onboarder/SKILL.md`.

## Usage

Navigate to your iOS project root and run:

```
/ios-onboarder:ios-onboard
```

Or specify a path:

```
/ios-onboarder:ios-onboard /path/to/ios-project
```

## What Gets Analyzed

| Area | What's Detected | Output File |
|---|---|---|
| **Project Structure** | `.xcodeproj`/`.xcworkspace`, source dirs, test targets, extensions | `CLAUDE.md` |
| **Dependencies** | SPM packages, CocoaPods, Carthage, categorized by purpose | `CLAUDE.md` + `rules/dependencies.md` |
| **Architecture** | MVVM, VIPER, TCA, MVC, Clean Architecture, Coordinators | `rules/architecture.md` |
| **UI Framework** | SwiftUI vs UIKit ratio, bridging patterns, storyboard usage | `rules/ui-framework.md` |
| **Concurrency** | async/await, Combine, RxSwift, completion handlers adoption levels | `CLAUDE.md` |
| **Networking** | HTTP library, API client pattern, error handling | `rules/networking.md` |
| **Testing** | XCTest, Quick/Nimble, snapshot testing, mocking approach | `rules/testing.md` |
| **Code Style** | SwiftLint rules, naming conventions, file organization | `rules/code-style.md` |
| **Error Handling** | Custom error types, logging, user-facing error patterns | `rules/error-handling.md` |
| **CI/CD** | GitHub Actions, Fastlane, Bitrise, Xcode Cloud | `CLAUDE.md` |

### Xcode MCP Server Integration (Optional)

If the [Xcode MCP server](https://developer.apple.com/documentation/xcode/giving-external-agents-access-to-xcode) is configured in your project's `.claude.json`, the tool automatically spawns a 4th analysis agent that extracts data unavailable through filesystem scanning:

```json
"mcpServers": {
  "xcode": {
    "type": "stdio",
    "command": "xcrun",
    "args": ["mcpbridge"]
  }
}
```

| MCP Tool (`mcp__xcode__*`) | What It Adds |
|---|---|
| **XcodeListWindows** | Entry point: resolves the `tabIdentifier` every other Xcode MCP tool requires |
| **XcodeLS** | Navigator structure and target membership (may differ from disk layout) |
| **GetTestList** | Exact test plan configuration (targets, enabled/disabled tests, tags) |
| **XcodeListNavigatorIssues** | Package resolution problems, config warnings, workspace health |
| **GetBuildLog** | SwiftLint warnings, deprecation notices from most recent build |
| **GetTargetBuildSettings** _(Xcode 27)_ | Resolved deployment target, Swift language mode, signing, Info.plist strategy |
| **XcodeListSchemes** / **XcodeListRunDestinations** _(Xcode 27)_ | Scheme inventory with sharing status, supported run destinations |

The analyzer is strictly read-only: it never triggers a build, run, or any project mutation. Tools marked _(Xcode 27)_ degrade gracefully on Xcode 26.3.

When MCP data is available, it takes precedence over filesystem scanning for test plans and project structure (Xcode's project model is authoritative). Without MCP, the three core agents provide sufficient analysis through filesystem scanning alone.

## Suggested Skills

After writing your instruction files, the tool suggests external [Agent Skills](https://github.com/vercel-labs/skills) that fit **your** stack, and only those. A SwiftData skill is offered only when SwiftData is actually used; the Xcode MCP skill only when the Xcode MCP server is available. Irrelevant skills are never shown.

Suggestions are presented as an optional multi-select checklist, drawn from a curated, fixed catalog. For each skill you pick, the tool prints the install commands (`npx skills add …`) alongside the native Claude Code `/plugin` commands for you to review and run; it never runs the install itself. Because a newly installed skill isn't active until you run `/reload-plugins` (a user-only command), the tool always ends with that reminder: it can't activate skills for you.

Current catalog:

| Skill | Source | Suggested when |
|---|---|---|
| [Swift Concurrency](https://github.com/AvdLee/Swift-Concurrency-Agent-Skill) | AvdLee | async/await, Combine→async migration, or Swift 6 / strict concurrency |
| [SwiftData Pro](https://github.com/twostraws/SwiftData-Agent-Skill) | twostraws | `import SwiftData` / `@Model` detected |
| [Xcode MCP Tools](https://github.com/vincenzpascarella/xcode-mcp-tools-skill) | vincenzpascarella | Xcode MCP server configured (full reference for all `mcp__xcode__*` tools) |

The catalog lives in [`ios-onboarder/assets/skill-suggestions.md`](ios-onboarder/assets/skill-suggestions.md). Add an entry there, with a repo, a detection **Gate**, and install commands, to suggest more skills.

## Translating to Other Agents

The `CLAUDE.md` + `.claude/rules/` output is canonical. On request, the tool translates it into other agents' native formats (Phase 8). It never hand-authors those files as a separate source: edit `CLAUDE.md` and re-translate.

| Target | Output | Scoping |
|---|---|---|
| **Cursor** | `.cursor/rules/*.mdc` with `globs` + `alwaysApply` | Native selective loading, the closest match to `.claude/rules/` path scoping |
| **Codex / Gemini / Kimi** | a lean root `AGENTS.md` (under 200 lines) + `.agent-rules/*.md` side files + `docs/` overflow | Flat: `AGENTS.md` carries the load-bearing rules; side files are reference the agent does not auto-load |

Cursor is the highest-fidelity non-Claude target because `.mdc` + `globs` reproduces the path-scoped selective loading. The `AGENTS.md` family has no glob scoping, so its root file carries the essential rules and the side files hold directory-scoped detail for manual reference.

The per-target transforms live in [`ios-onboarder/assets/translations/`](ios-onboarder/assets/translations/), one file per format, read only when that target is selected. Each file is both the machine instruction and human-readable documentation of what the output will look like. Add a new `translations/<agent>.md` to support another agent.

### Three ways to translate

- **Natural language (any skill-capable agent):** ask the skill directly, e.g. "translate my CLAUDE.md to Cursor" or "make this work with Codex". This is the portable path; it needs no command support.
- **Command (Claude Code / Cursor):** `/ios-onboarder:ios-translate [cursor|codex|gemini|kimi|all]` runs translate-only against an existing `CLAUDE.md`, no re-scan.
- **End of onboarding:** a fresh `ios-onboard` offers translation as its final step.

### Running on agents without an interactive tool

Every user question flows through an interactivity ladder: a structured tool (`AskUserQuestion`) when the host has one, otherwise a plain prose question with an explicit closed set of answers, otherwise an invocation argument, otherwise a safe default. The skill never hard-depends on a Claude-specific tool, so it runs on agents that lack one and on non-interactive (CI/headless) runs.

## Plugin Structure

```
ios-onboarder/                               # Repo root
├── .claude-plugin/
│   ├── marketplace.json                     # Marketplace entry
│   └── plugin.json                          # Plugin manifest
├── .codex-plugin/
│   └── plugin.json                          # Codex plugin manifest
├── .cursor-plugin/
│   └── plugin.json                          # Cursor plugin manifest
├── .kimi-plugin/
│   └── plugin.json                          # Kimi plugin manifest
├── .opencode/
│   └── plugins/
│       └── ios-onboarder.js                 # OpenCode plugin entry point
├── ios-onboarder/
│   ├── SKILL.md                             # 8-phase onboarding + translation workflow
│   ├── assets/
│   │   ├── skill-suggestions.md             # Catalog of external skills to suggest (Phase 7)
│   │   ├── translations/                     # Per-target transforms, read on demand (Phase 8)
│   │   │   ├── cursor.md                     # Cursor .mdc + globs transform
│   │   │   └── agents-md.md                  # AGENTS.md family (Codex/Gemini/Kimi) transform
│   │   └── templates/
│   │       ├── claude-md.md                  # Root CLAUDE.md template
│   │       ├── rules/
│   │       │   ├── architecture.md           # Architecture rules template
│   │       │   ├── ui-framework.md           # UI framework rules template
│   │       │   ├── testing.md                # Testing rules template
│   │       │   ├── code-style.md             # Code style rules template
│   │       │   ├── networking.md             # Networking rules template
│   │       │   ├── dependencies.md           # Dependencies rules template
│   │       │   └── error-handling.md
│   │       └── skills/
│   │           └── rule-docs/                # Reference skill template (on-demand docs)
│   │               ├── SKILL.md
│   │               └── references/
│   │                   └── topic-guide.md
│   ├── commands/
│   │   ├── ios-onboard/
│   │   │   └── ios-onboard.md                # /ios-onboarder:ios-onboard entry point
│   │   └── ios-translate/
│   │       └── ios-translate.md              # /ios-onboarder:ios-translate entry point
│   ├── agents/                              # Claude Code subagents (model: sonnet, tools)
│   │   ├── ios-repo-scanner.md               # Project structure analysis
│   │   ├── ios-dependency-scanner.md         # Dependency & tech stack analysis
│   │   ├── ios-architecture-scanner.md       # Architecture & pattern detection
│   │   ├── ios-xcode-mcp-analyzer.md         # Xcode MCP integration (optional)
│   │   └── ios-rules-conflict-resolver.md    # Multi-file conflict resolution
│   └── agents-cursor/                        # Cursor-native copies (model: inherit, readonly)
│       ├── ios-repo-scanner.md
│       ├── ios-dependency-scanner.md
│       ├── ios-architecture-scanner.md
│       ├── ios-xcode-mcp-analyzer.md
│       └── ios-rules-conflict-resolver.md
├── package.json
├── README.md
└── LICENSE
```

### Command vs Skill

The plugin exposes three entry points:

| Entry point | Name | Role |
|---|---|---|
| **Command** | `ios-onboard` | User-facing entry point. Runs pre-flight checks (verifies iOS project, warns on uncommitted changes), then delegates to the skill. **This is what you invoke.** |
| **Command** | `ios-translate` | Translate-only wrapper. Runs Phase 8 against an existing `CLAUDE.md`, no re-scan. Sugar for hosts with command support; other agents trigger the same behavior in natural language. |
| **Skill** | `ios-onboarder` | The full 8-phase implementation (onboard + translate). Invoked by the commands, or directly in natural language; bypasses pre-flight checks if called directly. |

## Design Principles

- **Under 200 lines:** Root CLAUDE.md stays lean. Detailed conventions go in path-scoped rules files.
- **Concrete and verifiable:** Every generated instruction is something Claude can verify compliance with.
- **Zero assumptions:** Every auto-filled value traces to evidence in the codebase. Ambiguities trigger user questions.
- **Non-destructive:** All analysis is read-only. Files are written only after verification.
- **Respect existing work:** Existing CLAUDE.md and rules files go through semantic conflict resolution.
- **Omit, don't stub:** Topics with no detected conventions produce no file, not an empty file.
- **Path scoping:** Rules files use actual project directory paths in `paths:` frontmatter, not generic patterns.

### Token Efficiency

Generated output follows a two-tier model optimized for context window efficiency:

| Tier | Location | Loaded | Content |
|---|---|---|---|
| **Rules** | `.claude/rules/*.md` | At session start (path-scoped ones only when matching) | Lean directives: max 80 lines, project-specific only, max 1 example |
| **Reference** | `.claude/skills/rule-docs/` | On demand (`/rule-docs`) | Extended examples, anti-patterns, legacy docs, decision trees; for all rule topics |

Rules files stay compact by excluding standard Swift/iOS knowledge Claude already knows and moving extended content to a [reference skill](https://code.claude.com/docs/en/skills#add-supporting-files) that loads only when invoked.

Pre-existing rules that contain meta/process content (not code-related) are suggested for removal or migration to the reference skill during conflict resolution.

## Customizing Templates

Edit files in `ios-onboarder/assets/templates/` to customize the output. Placeholders follow the format `[Fill in: description]`. Add or remove rules templates as needed; the skill only generates files that have content.

## Requirements

- An AI coding agent that supports Agent Skills (Claude Code, Codex, Cursor, Gemini CLI, Kimi Code, OpenCode, or [other compatible agents](https://github.com/vercel-labs/skills))
- An iOS project (Xcode project or SPM-based)
- Optional: [Xcode MCP server](https://developer.apple.com/documentation/xcode/giving-external-agents-access-to-xcode) for enhanced project model analysis

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT. See [LICENSE](LICENSE) for details.