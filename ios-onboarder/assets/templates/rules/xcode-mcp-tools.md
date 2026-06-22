---
description: "Xcode MCP tool preferences, when to use MCP tools vs built-in tools vs shell commands"
---

# Xcode MCP Tools

Prefer MCP tools (`mcp__xcode__*`) over shell equivalents when the Xcode MCP server is active.

## Always Use

| Tool | Replaces | Rule |
|---|---|---|
| `BuildProject` | `xcodebuild build` | Run after every code change to verify correctness |
| `DocumentationSearch` | Web search | Search before any unfamiliar Apple API. Do NOT assume overloads exist |
| `RenderPreview` | — | Verify SwiftUI views after visual changes |
| `XcodeRefreshCodeIssuesInFile` | — | Fastest compile check for single-file edits (seconds, not minutes) |

## Testing

- `GetTestList`: discover tests from active test plan (prerequisite for `RunSomeTests`)
- `RunSomeTests`: run specific tests by identifier; use for TDD workflow
- `RunAllTests`: full suite; use before commits
- `GetBuildLog`: inspect failures/warnings by severity after `BuildProject`

## Project Structure

These tools preserve `.xcodeproj` integrity. **Always use instead of filesystem equivalents for project files:**

| MCP Tool | Instead of | Why |
|---|---|---|
| `XcodeMV` | `mv` / `git mv` | Updates all Xcode references and target memberships |
| `XcodeWrite` | `Write` (for new files) | Adds file to project navigator and target automatically |
| `XcodeRM` | `rm` | Removes both project reference and file, avoids "red" broken references |
| `XcodeMakeDir` | `mkdir` | Creates directory and corresponding group in navigator |

## Prefer Built-in Tools

These MCP wrappers add XPC overhead. Use built-in tools unless you specifically need project-path resolution:

`XcodeRead` -> `Read` | `XcodeUpdate` -> `Edit` | `XcodeLS` -> `Glob`/`ls` | `XcodeGlob` -> `Glob` | `XcodeGrep` -> `Grep`

## Other Tools

- `ExecuteSnippet`: scoped REPL: run code in a file's context without a full build. Useful for verifying API behavior.
- `XcodeListNavigatorIssues`: surface package resolution, config, and signing issues beyond build errors.

## Fallback

If any MCP tool call fails, fall back to the equivalent shell command and report the MCP failure.