# Repository Guidelines

## Project Structure & Modules
- `src/GitHubCompanion`: Swift 6 menu bar app (usage/credits probes, icon renderer, settings). Keep changes small and reuse existing helpers.
- `test/GitHubCompanionTests`: XCTest coverage for usage parsing, status probes, icon patterns; mirror new logic with focused tests.
- `scripts`: build/package helpers (`bootstrap.sh`, `lint.sh`, `test.sh`, `dev_run.sh`, `compile_and_run.sh`, `package_app.sh`, `sign-and-notarize.sh`, `make_appcast.sh`, `build_icon.sh`).
- `docs`: release notes and process (`docs/RELEASING.md`, screenshots). Root-level zips/appcast are generated artifacts—avoid editing except during releases.

## Coding Style & Naming
- Enforce SwiftFormat/SwiftLint: run `swiftformat src test` and `swiftlint --strict`. 4-space indent, 120-char lines, explicit `self` is intentional—do not remove.
- Favor small, typed structs/enums; maintain existing `MARK` organization. Use descriptive symbols; match current commit tone.

## Testing Guidelines
- Add/extend XCTest cases under `test/GitHubCompanionTests/*Tests.swift` (`FeatureNameTests` with `test_caseDescription` methods).
- Always run `swift test` before handoff; add fixtures for new parsing/formatting scenarios.
- After any code change, run `pnpm check` and fix all reported format/lint issues before handoff.

## Commit & PR Guidelines
- Commit messages: short imperative clauses (e.g., “Improve usage probe”, “Fix icon dimming”); keep commits scoped.
- PRs/patches should list summary, commands run, screenshots/GIFs for UI changes, and linked issue/reference when relevant.

## Agent Notes
- Use the provided scripts and package manager (SwiftPM); avoid adding dependencies or tooling without confirmation.
- Validate behavior against the freshly built bundle; restart via the pkill+open command above to avoid running stale binaries.
- After any code change that affects the app, always rebuild and restart the app using the command above before validating behavior.
- If you edited code, run compile and run before handoff; it kills old instances, builds, tests, packages, relaunches, and verifies the app stays running.
- Per user request: after every edit (code or docs), rebuild and restart using compile and run so the running app reflects the latest changes.
- Release script: keep it in the foreground; do not background it—wait until it finishes.
- Prefer modern SwiftUI/Observation macros: use `@Observable` models with `@State` ownership and `@Bindable` in views; avoid `ObservableObject`, `@ObservedObject`, and `@StateObject`.
- Favor modern macOS 15+ APIs over legacy/deprecated counterparts when refactoring (Observation, new display link APIs, updated menu item styling, etc.).
- Keep provider data siloed: when rendering usage or account info for a provider (Claude vs Codex), never display identity/plan fields sourced from a different provider.***
- Claude CLI status line is custom + user-configurable; never rely on it for usage parsing.

## Automation Workflow
- Run `scripts/bootstrap.sh` once per machine to verify toolchain readiness.
- Run `scripts/lint.sh` before sharing changes (swiftformat + swiftlint + pnpm checks).
- Run `scripts/test.sh` before handoff.
- Use `scripts/dev_run.sh` for fast local debug runs.
- Use `scripts/compile_and_run.sh` after every edit to rebuild, package, relaunch, and verify the app stays running.
- Use `scripts/package_app.sh` for release builds and to refresh the `dist/` bundle.
