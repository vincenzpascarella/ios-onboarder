# Skill Suggestions Catalog

This is the source list of external Agent Skills the onboarder may suggest at the end of a run (Phase 7). Each skill is suggested ONLY when its **Gate** matches the analyzed project, so a project never gets an irrelevant suggestion (e.g. no SwiftData skill for a Core Data project).

The onboarder reads this file, evaluates each **Gate** against the Phase 2 findings, and presents the matching subset as a multi-select checklist. It never auto-installs and it never runs the install itself: it prints the commands for the user to review and run, and always leaves the activation step to the user.

---

## swift-concurrency

- **Name:** Swift Concurrency
- **Repo:** `AvdLee/Swift-Concurrency-Agent-Skill`
- **Maintainer:** Antoine van der Lee
- **Value:** Expert guidance on actors, async/await, `Sendable`, data-race safety, and Swift 6 / strict-concurrency migration.
- **Gate:** The project uses Swift Concurrency (`async`/`await` or `actor`), is migrating from Combine/completion handlers to async, or enables Swift 6 language mode / strict concurrency checking. Skip for pure legacy completion-handler codebases on old Swift with no concurrency adoption.
- **npx:** `npx skills add https://github.com/AvdLee/Swift-Concurrency-Agent-Skill --skill swift-concurrency -a claude-code -y`
- **plugin:**
  - `/plugin marketplace add AvdLee/Swift-Concurrency-Agent-Skill`
  - `/plugin install swift-concurrency@swift-concurrency-agent-skill`

## swiftdata-pro

- **Name:** SwiftData Pro
- **Repo:** `twostraws/SwiftData-Agent-Skill`
- **Maintainer:** Paul Hudson
- **Value:** Targets common SwiftData mistakes LLMs make: `@Model`, `@Query`, predicates, indexes, migrations, and relationships.
- **Gate:** SwiftData is used: `import SwiftData`, `@Model`, `@Query`, or a `ModelContainer`/`ModelContext` appears in the codebase. Skip for Core Data, Realm, GRDB, or no-persistence projects.
- **npx:** `npx skills add https://github.com/twostraws/SwiftData-Agent-Skill --skill swiftdata-pro -a claude-code -y`
- **plugin:**
  - `/plugin marketplace add twostraws/SwiftData-Agent-Skill`
  - `/plugin install swiftdata-pro@swiftdata-agent-skill`

## swiftui-expert

- **Name:** SwiftUI Expert
- **Repo:** `AvdLee/SwiftUI-Agent-Skill`
- **Maintainer:** Antoine van der Lee
- **Value:** Expert guidance on SwiftUI state management, view composition, navigation, performance, Swift Charts, animations, accessibility, and iOS 26+ Liquid Glass adoption.
- **Gate:** The project uses SwiftUI: `import SwiftUI`, `View`/`@State`/`@Observable` types, or `.swift` view files appear in the codebase. Skip for pure UIKit/AppKit projects with no SwiftUI adoption.
- **npx:** `npx skills add https://github.com/AvdLee/SwiftUI-Agent-Skill --skill swiftui-expert-skill -a claude-code -y`
- **plugin:**
  - `/plugin marketplace add AvdLee/SwiftUI-Agent-Skill`
  - `/plugin install swiftui-expert@swiftui-expert-skill`

## xcode-mcp-tools

- **Name:** Xcode MCP Tools
- **Repo:** `vincenzpascarella/xcode-mcp-tools-skill`
- **Maintainer:** Vincenzo Pascarella
- **Value:** Full reference for all 47 `mcp__xcode__*` tools: when to use each, parameters, version compatibility, and workflow chaining. Replaces the old generated `xcode-mcp-tools.md` rule.
- **Gate:** The Xcode MCP server is configured or available for this project: the `mcp__xcode__XcodeLS` tool exists in the session, an `xcode` MCP server is declared in `.mcp.json`/`.claude.json`, or Xcode 26+'s `mcpbridge` is present. Skip if no Xcode MCP server is in use.
- **npx:** `npx skills add vincenzpascarella/xcode-mcp-tools-skill --skill xcode-mcp-tools -a claude-code -y`
- **plugin:**
  - `/plugin marketplace add vincenzpascarella/xcode-mcp-tools-skill`
  - `/plugin install xcode-mcp-tools@xcode-mcp-tools-skill`

---

## How to add a skill

Append a new `##` section following the fields above. Every entry needs:

- **Repo** (`owner/name`), **Maintainer**, and a one-line **Value**.
- A concrete **Gate** phrased as a detection condition against the analyzed project; the onboarder only suggests skills whose gate matches, so vague gates cause bad suggestions.
- Both an **npx** command (host-agnostic) and the **plugin** commands (Claude Code native). Confirm the exact `--skill` name and `name@marketplace` identifier against the skill's own README before adding.