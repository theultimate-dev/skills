# Changelog

All notable changes to the `product-context` plugin are documented in this file. Changes to the marketplace and the repository around it are in the [root changelog](../../CHANGELOG.md).

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/),
and this plugin adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Releases are tagged `product-context--vX.Y.Z`.

## [Unreleased]

## [0.3.0] - 2026-11-29

### Changed

- `structuring-product-context` says which research is committed: a note that a layer file, a decision or a bet's context pack cites, a note whose verdict stops the same question being asked again, and the migration map. Other research stays in a working folder the repository ignores, or in a folder outside it, so the research layer holds only notes later sessions read. The `AGENTS.md` template states the same rule, and adopting documents drops evidence no claim needs, since git history keeps the original.
- `reconciling-product-context` delivers the audit report in the conversation and commits nothing for it. A finding you defer gets a home a later session finds: the risk or open-question register for a real product risk or question, otherwise an issue drafted for the context repository's host. The audit adds a check for committed research notes that nothing cites, and treats a link to an untracked note as broken.
- `reconciling-product-context` closes a bet in the same order as the implementation loop's close-out: it reads the work item's planning files from the code repository's base, which keeps them until the bet is `done` or `dropped`. When the code side's final-state pull request is still open, or the hand-back says one is needed and none has merged, it tells you and waits for it before closing. When the code side already closed the work item out, shown by a merged close-out pull request or by a removal commit whose parent holds the work item's files, it reads the files at that parent and names it in the outcome log. These lookups use the folder where the code repository keeps its specs. After writing `done` or `dropped`, it tells you the code repository can now close out the work item.
- `designing-system-architecture` in as-built mode reads the work item's `spec.md` and `roadmap.md` from the code repository's base while the work item is open, and from the commit before the close-out removed them once it is closed out, so running it on request after a bet closed still finds them.

## [0.2.1] - 2026-11-18

### Changed

- `designing-system-architecture` now names the `software-architecture` plugin for architecture work in a code repository that has no product context repository, and says that a study from it arrives as input.

## [0.2.0] - 2026-11-08

### Changed

- `structuring-product-context` restructures a prototype context into the full profile when its graduation trigger fires: notes split into the registers, closed prototype bets kept under `roadmap/v0/`, built requirements and architecture given the version they shipped in.

## [0.1.0] - 2026-10-20

### Added

- `structuring-product-context` skill: sets up a product context repository, a Markdown repository kept apart from the code that holds a long-running product's whole context in layers sorted by how often they change: product, architecture, decisions, and a roadmap of bets. It adopts the documents you already have by mapping every section to its new home, raising conflicts and duplicates as open questions, and moving nothing until you approve the map. It writes the `AGENTS.md` map and the house rules that keep the repository coherent over months.
- `curating-product-requirements` skill: keeps the product layer of the context repository true and small: the overview, the glossary, actors and use cases, and a requirement catalogue whose IDs never change and whose rows are dropped with a reason rather than deleted. It folds product briefs, product/design handoffs, feedback and rules learned in closed bets into the catalogue without duplicates, maps their local IDs to catalogue IDs, and asks you whenever a new input contradicts an existing requirement or decision.
- `designing-system-architecture` skill: keeps one living architecture for the product, from the C4 context and containers down to components where they pay, with runtime scenarios, data, deployment, cross-cutting rules, and the contracts several bets share. Every section says which version it arrives in and whether it is planned or built. It settles what must exist before the first bet, writes each shared contract when the bets that use it are shaped and before any of them is ready, refreshes the design at each version boundary, records consequential choices as decisions, and leaves how to build each piece to the implementation loop.
- `planning-product-roadmaps` skill: plans the product's versions and the gate between each, writes a brief per version with its outcome, scope and milestones cut as release slices with exit criteria you judge, derives which requirements land in which milestone from the catalogue, and keeps one register of risks and one of open questions. Ask it for the product's status or what's next: it answers from the bets themselves and names the one action that unblocks the most.
- `shaping-bets` skill: cuts a milestone into bets, units of work sized for an agent and closer to epics than to tasks. Each bet has a fixed appetite (one plan, or two to three), an outcome you can demo, the requirement IDs it covers, observable acceptance criteria, no-gos, rabbit holes, scope that may be cut, and an ordered list of what to read. It checks that every requirement of the milestone is covered exactly once, checks readiness, pins the context repository's commit, and gives you the line that starts the `product-engineering` loop on the bet. When the loop stops a bet that outgrew its appetite, it reshapes the bet and gives you the kickoff line that resumes it at the new commit; a bet you decide not to hand over, it drops.
- `reconciling-product-context` skill: closes a bet once its pull requests merge. It reads the code repository and its pull requests without changing them, confirms that every acceptance criterion was observed on merged code or cut in your words, and brings the context repository in line with what was built: requirement statuses, the architecture as built, contract details settled during implementation, links to the implementation decisions that moved the architecture, the risk and question registers, the bet's outcome log, and every derived index. It also closes a bet in delivery that you drop. Run it as an audit too, to find broken links, reused IDs, requirements no bet covers, stale indexes and facts kept in two places.

[Unreleased]: https://github.com/theultimate-dev/skills/compare/product-context--v0.3.0...HEAD
[0.3.0]: https://github.com/theultimate-dev/skills/compare/product-context--v0.2.1...product-context--v0.3.0
[0.2.1]: https://github.com/theultimate-dev/skills/compare/product-context--v0.2.0...product-context--v0.2.1
[0.2.0]: https://github.com/theultimate-dev/skills/compare/product-context--v0.1.0...product-context--v0.2.0
[0.1.0]: https://github.com/theultimate-dev/skills/releases/tag/product-context--v0.1.0
