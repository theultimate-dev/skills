# Changelog

All notable changes to the `product-engineering` plugin are documented in this file. Changes to the marketplace and the repository around it are in the [root changelog](../../CHANGELOG.md).

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/),
and this plugin adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Releases are tagged `product-engineering--vX.Y.Z`.

## [Unreleased]

## [0.4.0] - 2026-12-30

### Changed

- Reviews now decide what blocks by its effect. Any confirmed defect that gives a wrong result, opens a security hole, loses or exposes data, crashes or hangs is `blocking`, also on an edge path that no acceptance criterion covers. So is breaking a project rule marked mandatory. Before, many of these were rated `should-fix`.
- A `should-fix` finding no longer holds the verdict at REQUEST CHANGES or starts another review round. It is fixed along with a blocking finding when a repair runs anyway, and otherwise listed in the review or deferred to an issue. Expect fewer review rounds, and read the open should-fix findings in the review when you want them done.

## [0.3.0] - 2026-11-29

### Added

- The loop now ends every work item that has a planning folder with a close-out. Once every other pull request of the work item has merged, one docs-only pull request on `docs/<work-item-slug>-close-out` removes the work item's folder (`docs/product-engineering/<work-item-slug>/` by default, or wherever your project keeps specs), so later sessions no longer search and read the spec, roadmap and plans of finished work. Before it removes anything, it checks that every consequential decision is a record in your decision log, or in the place you named when the project has none, that what the work item learned about verifying your project is in `verification-profile.md`, and that deferred findings and follow-ups are issues. What has no home moves in the same pull request, or the folder stays and the finish report says why. `verification-profile.md` stays. A quick fix has no folder and no close-out.
- The roadmap, and the `## Plan` section of a small change, name the close-out as the work item's last slice, so approving the roadmap at G4 covers it. On a bugfix, the intake question asks about it. It is `agent` category unless your pull request policy or the autonomy contract says otherwise. Its merge gate reads the autonomy contract from the base branch, where the file still exists until the close-out merges, and the close-out pull request quotes that contract with the base commit it came from, so the record of what authorized the merge outlives the folder.

### Changed

- On a bet, the close-out waits for the context side: the loop hands the results back, the bet is closed in the context repository as `done` or `dropped`, and then the close-out runs. A stopped or partial bet keeps the folder, because the context side reads it from the base branch. The docs-only pull request that brings decisions made after the last slice to the base branch is now called the final-state slice, on `docs/<work-item-slug>-final-state` by default. When you resume a bet whose pull requests have all merged and that reads `done` or `dropped`, the loop goes straight to the close-out at the bet's original pin, without a drift check or a re-pin.
- Resuming a work item whose folder is gone now looks for its close-out first: a merged close-out pull request, or a commit that removed the whole folder. An interrupted close-out or final-state pull request is resumed where it stopped, never started twice. A closed-out work item is reported from the host instead of being started again, and new work on the same subject can read the old spec from git history.
- Each pull request's `Plan:` line now names what it delivers at that pull request's head commit: a plan file, the `## Plan` section of `spec.md` on a small change, or `spec.md` on a bugfix without a roadmap, so it still resolves after the close-out. A quick fix, the final-state slice and the close-out each have their own `none` form.
- `brainstorming-solutions` starts a decision log when the project has none, with the consequential decision as its first record, unless you decline. When you decline, it asks where the decision should live once the work item closes, and the close-out moves it there.
- `verifying-implementation` saves evidence inside the repository only in a path the project ignores, and the verification profile template has a row for the evidence path.
- `verification.md` and `review.md`, written when a work item has no pull request, are removed with the folder at the close-out.

## [0.2.1] - 2026-11-18

### Changed

- `brainstorming-solutions` now sends a choice about the system as a whole (a new system, a boundary between applications, a store, one deployable or several) to `exploring-architecture-options` when that skill is installed, and keeps choices inside one work item.

## [0.2.0] - 2026-10-20

### Added

- The loop implements bets from a product context repository, such as those the `product-context` plugin shapes, and works the same for every other work item. Hand `running-implementation-loops` a bet, or the kickoff line that names it, and the loop:
  - reads the context repository at the bet's pinned commit and never writes there;
  - imports the bet's requirements and acceptance criteria word for word, and interviews you only about what the bet leaves open, adding engineering criteria as `AC-E1`, `AC-E2`;
  - follows the decisions and contracts the bet relies on, and stops for you when a choice would change them;
  - keeps the plans within the bet's appetite: one plan for M, two or three for L. When the work outgrows it, or would cross a no-go, it stops and offers you the options: cut the `~` scope, extend the appetite, reshape the bet, or drop it;
  - checks every pull request against the context contracts and decisions the bet relies on, treats a deviation as a scope change that waits for you, and names the bet in the pull request;
  - ends with a hand-back in the finish report: which pull request delivered each criterion, what was cut, the decisions made, and anything the context repository should learn. A decision made after the last pull request reaches the base branch first, through one docs-only pull request.

### Changed

- Task briefs name the decisions that bind the task, and carry requirement IDs exactly as `spec.md` writes them, including upstream IDs such as `ABC-01`. The intent reviewer accepts those IDs too.
- Changing an acceptance criterion's text or its verification row in `spec.md`, for example when the spec is reopened, now invalidates that criterion's results on every open PR slice that claims it, so they are observed again before a merge.

## [0.1.0] - 2026-09-28

### Added

- Nine skills built around one implementation loop. `running-implementation-loops` picks the track for the work item (quick fix, bugfix, small change, feature, new app, refactor, spike) and runs the stages it needs.
- Four stages where you take part:
  - `specifying-work-items` interviews you and writes `spec.md`.
  - `brainstorming-solutions` lays out distinct approaches for you to pick from.
  - `defining-verification` agrees how the agent will prove the work runs.
  - `planning-implementation` turns it into a roadmap of PR slices with an autonomy contract you approve.
- Four stages the agent runs alone:
  - `implementing-plans` builds each slice.
  - `verifying-implementation` starts the app and drives it (browser, API, CLI) to observe every acceptance criterion.
  - `reviewing-code-changes` runs a quick intent review before the PR and a five-lens review (architecture, security, conventions and idioms, efficiency, intent) on it.
  - `shipping-pull-requests` opens one PR per slice, marks it for human or agent review, and merges agent-reviewed PRs only when checks pass on the reviewed head and you authorized it.

[Unreleased]: https://github.com/theultimate-dev/skills/compare/product-engineering--v0.4.0...HEAD
[0.4.0]: https://github.com/theultimate-dev/skills/compare/product-engineering--v0.3.0...product-engineering--v0.4.0
[0.3.0]: https://github.com/theultimate-dev/skills/compare/product-engineering--v0.2.1...product-engineering--v0.3.0
[0.2.1]: https://github.com/theultimate-dev/skills/compare/product-engineering--v0.2.0...product-engineering--v0.2.1
[0.2.0]: https://github.com/theultimate-dev/skills/compare/product-engineering--v0.1.0...product-engineering--v0.2.0
[0.1.0]: https://github.com/theultimate-dev/skills/releases/tag/product-engineering--v0.1.0
