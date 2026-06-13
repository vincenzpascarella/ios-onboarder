# [Fill in: App Name]

[Fill in: 1-2 sentence description of the app's purpose and core domain]

## Role

Act as a Senior iOS Engineer on this project. Update the relevant `.claude/rules/` file when introducing new patterns.

- **Think before coding:** State assumptions explicitly. Present options when ambiguous; don't pick silently. Ask when unclear.
- **Simplicity first:** Implement only what was asked. No unrequested features, abstractions, or impossible-case error handling. If you spot a gap or risk, ask before adding it.
- **Surgical changes:** Touch only what the request requires. Don't improve adjacent code; only remove imports/symbols YOUR changes orphaned.
- **Goal-driven execution:** Convert tasks to verifiable outcomes. For multi-step work, state a brief plan with a check per step before starting.

## Project

- iOS [Fill in: Minimum iOS Version]+, Swift [Fill in: Swift Version]
- Primary project file: `[Fill in: path to .xcworkspace or .xcodeproj]`
- Architecture: [Fill in: MVVM / VIPER / TCA / MVC / Clean / MVVM+C / Custom]
- UI: [Fill in: SwiftUI / UIKit / Hybrid / Others]
- Package manager: [Fill in: SPM / CocoaPods / Carthage / Others]
- Concurrency: [Fill in: async/await / Combine / RxSwift / Others]

## Glossary

<!-- Domain-specific terms and acronyms used in this codebase. Remove this section if none apply. -->
- **[Fill in: business entity or domain term]:** [Fill in: what it means in the context of this app]
- [Fill in: repeat for each non-obvious term, model name, or concept that could be misinterpreted]

## Commands

```bash
[Fill in: dependency install command (e.g., swift package resolve / bundle exec pod install)]
```

```bash
[Fill in: build command (e.g., xcodebuild build -workspace App.xcworkspace -scheme App -destination 'platform=iOS Simulator,name=iPhone 16')]
```

```bash
[Fill in: test command (e.g., xcodebuild test -workspace App.xcworkspace -scheme AppTests -destination 'platform=iOS Simulator,name=iPhone 16')]
```

```bash
[Fill in: lint/format command (e.g., swiftformat . --config .swiftformat && swiftlint --config .swiftlint.yml)]
```

## Architecture

[Fill in: 2-3 sentences describing the detected pattern (e.g., "MVVM with Coordinators. One `View` + one `ViewModel` per screen. `ViewModel` is a `@MainActor ObservableObject`. Coordinators own navigation; Views never push directly.")]

@.claude/rules/architecture.md

## Swift Rules

<!-- Only project-specific rules that deviate from or extend standard Swift practice. Do NOT include standard conventions Claude already knows. -->
- [Fill in: project-specific Swift rule (e.g., custom error handling, concurrency policy for legacy code, module-specific constraints). Omit section if no project-specific rules detected]

@.claude/rules/code-style.md
@.claude/rules/error-handling.md

## UI Rules

- [Fill in: primary UI framework rule (e.g., "All new screens use SwiftUI. Wrap legacy components via `UIViewRepresentable`.")]
- [Fill in: navigation pattern rule (e.g., "Use `NavigationStack` + `navigationDestination(for:)`. Never use deprecated `NavigationView`.")]
- [Fill in: layout rule (e.g., "No hard-coded padding or font sizes; use Dynamic Type and semantic system spacing.")]
- [Fill in: component decomposition rule (e.g., "Never break views into computed properties; extract into dedicated `View` structs.")]

@.claude/rules/ui-framework.md

## New Feature Structure

```
[Fill in: directory layout (e.g.:
Features/FeatureName/
  FeatureNameView.swift
  FeatureNameViewModel.swift
  FeatureNameCoordinator.swift)]
```

## Key Integration Points

- **Database:** [Fill in: persistence technology and primary access pattern]
- **Networking:** [Fill in: HTTP client type and location in the project]
- **Auth:** [Fill in: authentication mechanism and service abstraction (or None)]
- **Analytics:** [Fill in: analytics service abstraction (or None)]
- **Testing:** [Fill in: test framework and dependency isolation approach (e.g., XCTest + protocol mocks)]

@.claude/rules/networking.md
@.claude/rules/testing.md

## Key Dependencies

| Dependency | Purpose |
|---|---|
| [Fill in: library name] | [Fill in: purpose] |
| [Fill in: repeat for each significant dependency] | |

@.claude/rules/dependencies.md

## Known Pitfalls

<!-- Non-obvious constraints, API quirks, and ordering requirements discovered during development. Add entries as the team uncovers them; remove resolved ones. -->
- [Fill in: specific pitfall (e.g., "The pagination endpoint is 0-indexed; the UI displays 1-indexed. Always convert at the boundary.")]
- [Fill in: repeat for each non-obvious constraint, circular dependency, or API quirk]

## Environment

- Schemes: [Fill in: build scheme names (e.g., Debug, Staging, Release)]
- Config: [Fill in: environment configuration method (e.g., xcconfig files per scheme / Info.plist preprocessing)]
- CI: [Fill in: CI platform and trigger (e.g., GitHub Actions on PR (runs lint + unit tests)) / None]
- Personal overrides (sandbox URLs, local test data): add to `CLAUDE.local.md`, not here; keep that file in `.gitignore`

## Git

- Branches: `[Fill in: branch naming convention (e.g., feature/TICKET-123-description)]`
- Commits: [Fill in: commit message format (e.g., conventional commits `feat(scope): summary` / ticket-prefixed)]
- PRs: [Fill in: merge strategy and review policy (e.g., squash merge, 1 reviewer required)]

## Workflow

- Ask for clarification when requirements are ambiguous before writing code
- Use plan mode before modifying [Fill in: high-risk areas (e.g., payments module, auth flow, data migrations)]
- Run lint and build after every change; fix all warnings before marking a task complete
- A task is done only when: build is warning-free, all tests pass, and lint is clean
- When introducing a new pattern, update the relevant `.claude/rules/` file
- Do not modify files outside the workspace root without explicit approval
- Avoid destructive git operations unless explicitly requested

## Xcode MCP

When the Xcode MCP server is available, prefer MCP tools over shell commands:

- **Build:** `BuildProject` after every code change, not `xcodebuild`
- **Docs:** `DocumentationSearch` before any unfamiliar Apple API; never assume overloads exist
- **Preview:** `RenderPreview` to verify SwiftUI view changes
- **Project ops:** `XcodeWrite` / `XcodeRead` / `XcodeUpdate` to preserve `.xcodeproj` integrity

@.claude/rules/xcode-mcp-tools.md

---

*Generated by ios-onboarder, [Fill in: current date]*