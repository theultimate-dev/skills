# Changelog

All notable changes to the `theultimate-dev` marketplace and the repository around it are documented in this file: the plugin catalog, install routes, release assets, repository tooling, and every plugin release, with a link to its notes. Each plugin keeps its own changelog:

- [`dev-environment`](skills/dev-environment/CHANGELOG.md)
- [`foundations`](skills/foundations/CHANGELOG.md)
- [`harness-engineering`](skills/harness-engineering/CHANGELOG.md)
- [`product-context`](skills/product-context/CHANGELOG.md)
- [`product-design`](skills/product-design/CHANGELOG.md)
- [`product-engineering`](skills/product-engineering/CHANGELOG.md)
- [`product-prototyping`](skills/product-prototyping/CHANGELOG.md)
- [`prompt-engineering`](skills/prompt-engineering/CHANGELOG.md)
- [`software-architecture`](skills/software-architecture/CHANGELOG.md)

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Marketplace releases are tagged `vX.Y.Z`. Every plugin release is also a marketplace release, which lists the plugins released under Changed.

## [Unreleased]

## [0.6.5] - 2026-12-30

### Changed

- Plugins released with this version:
  - `product-engineering` [0.4.0](https://github.com/theultimate-dev/skills/releases/tag/product-engineering--v0.4.0): reviews decide what blocks a pull request by its effect, so a confirmed defect such as a wrong result, a security hole, lost data or a hang always blocks, on edge paths too, and smaller findings no longer cost another review round.

## [0.6.4] - 2026-12-25

### Changed

- Plugins released with this version:
  - `prompt-engineering` [0.6.0](https://github.com/theultimate-dev/skills/releases/tag/prompt-engineering--v0.6.0): `improving-prompts` has notes for Claude Opus 5.6, Sonnet 5.6, Fable 5.2 and Mythos 5.2, and for Gemini Helium and Gemini 4 Hydrogen, Neon and Carbon, so a prompt for one of them gets that model's own adjustments, such as fewer needless check-ins for Opus 5.6 and structured outputs instead of raw JSON for Helium.

## [0.6.3] - 2026-12-13

### Changed

- Plugins released with this version:
  - `prompt-engineering` [0.5.0](https://github.com/theultimate-dev/skills/releases/tag/prompt-engineering--v0.5.0): `improving-prompts` has notes for GPT-6.3 Astra, GPT-6.2 Astra and GPT-6.2 Sol, so a prompt for one of them gets that model's own adjustments, such as firm approval rules for GPT-6.3 Astra and encouragement to carry on for GPT-6.2.

## [0.6.2] - 2026-12-01

### Added

- Evaluation scenarios for `working-folders` in `evaluations/foundations/`: setting up a fresh repository, adopting one whose working folder is ignored with a trailing slash and has a colliding file, linking a new worktree, auditing committed working material with durable facts buried in a research note, the close-out check, and the mention question answered without setting anything up. A fixture script builds each repository with its worktrees, a manifest of every working file and the end state the scenario requires, and a check script grades the required links and store, the ignore pattern, and whether each working file survived at its path or an allowed rename. The pass criteria also require the person's yes, in the transcript, before every run that moves files or replaces a link. No agent trials have run yet.

### Changed

- Plugins released with this version:
  - `foundations` [0.3.0](https://github.com/theultimate-dev/skills/releases/tag/foundations--v0.3.0): the new `working-folders` skill keeps briefs, research, reviews and drafts out of git in one ignored folder that every worktree shares through a link, so removing a worktree no longer deletes them, and audits what is already committed into a map you approve.

## [0.6.1] - 2026-11-29

### Added

- Decision record [0023](decisions/0023-keep-what-later-sessions-need.md): a file stays in the repository only while a person or an agent needs it in a later session. It records why the plugins commit a work item's planning files only while the work item is open and then close it out, keep bets and architecture studies, commit research only where a file that stays cites it or it records a verdict, and keep briefs, findings, reviews and drafts out of git. It supersedes decisions 0009 and 0014 in part and adds to 0013, 0020 and 0022, which stay unchanged.

### Changed

- Plugins released with this version:
  - `product-engineering` [0.3.0](https://github.com/theultimate-dev/skills/releases/tag/product-engineering--v0.3.0): the loop ends a work item with a close-out: once everything else has merged, and on a bet once the context side has closed it, one docs-only pull request removes the work item's planning folder after its decisions and verification knowledge have a lasting home.
  - `product-context` [0.3.0](https://github.com/theultimate-dev/skills/releases/tag/product-context--v0.3.0): only research that a kept file cites or whose verdict settles a question is committed, the audit report stays in the conversation with a home for each deferred finding, and a bet is closed before the code repository removes its planning folder.
  - `software-architecture` [0.1.1](https://github.com/theultimate-dev/skills/releases/tag/software-architecture--v0.1.1): the architecture folder holds only the index, the page, the standing views and self-contained studies; working notes, briefs and saved reports go in an ignored working folder.
  - `product-design` [0.4.1](https://github.com/theultimate-dev/skills/releases/tag/product-design--v0.4.1): every skill says which discovery files your project commits and which are working material, and a rejected direction worth remembering goes into a decision record.
- `AGENTS.md` now says which files this repository keeps: decision records, evaluations, the verification profile and the folder of a work item that is still open. Working notes stay in the ignored `specifications/`, and a finished work item's folder is removed when the work item closes out.
- `docs/product-engineering/verification-profile.md` gains what the `software-architecture` work item learned about verifying this repository: running a skill's shell script on macOS and in a Linux container, checking how GitHub draws a Markdown file through a secret gist, and classifying the flags of a transcript scan.

### Removed

- The planning folders of three finished work items under `docs/product-engineering/`: `building-html-prototypes-design-trees`, `exploring-visual-directions-native-surfaces` and `software-architecture`. All their pull requests have merged, their decisions are in records 0016, 0017 and 0022, and their specs, roadmaps and plans remain in the git history. `evaluations/product-design/README.md` now names the two closed-out specs its criteria come from at commit `f4284f0`.

## [0.6.0] - 2026-11-18

### Added

- `software-architecture` plugin: skills for working on the architecture of a long-lived application in any repository, with Markdown views and Mermaid diagrams as the source of truth and one built HTML page for readers. Install it with `claude plugin install software-architecture@theultimate-dev`.
- Decision record [0022](decisions/0022-software-architecture-category.md): why architecture work on existing applications is its own `software-architecture` category, where its files live, and why its built page loads Mermaid from a pinned CDN address.
- The validator now keeps the `software-architecture` plugin's shared files identical across its skills: the view template, the view conventions and the scenario intake are listed in `MIRRORS`, and a copy that differs from its source fails the check.

### Changed

- Plugins released with this version:
  - `software-architecture` [0.1.0](https://github.com/theultimate-dev/skills/releases/tag/software-architecture--v0.1.0): first release, with five skills for the architecture of a long-lived application in any repository: recover what is really built with evidence, take a critical look, compare options, simplify without losing a guarantee, and draw it as Markdown views with Mermaid that everyone reads in one built `architecture.html`.
  - `product-engineering` [0.2.1](https://github.com/theultimate-dev/skills/releases/tag/product-engineering--v0.2.1): for a choice about the system as a whole, `brainstorming-solutions` hands off to `exploring-architecture-options` when that skill is installed.
  - `product-context` [0.2.1](https://github.com/theultimate-dev/skills/releases/tag/product-context--v0.2.1): `designing-system-architecture` names the `software-architecture` plugin for architecture work in a code repository that has no product context repository.
  - `product-prototyping` [0.2.1](https://github.com/theultimate-dev/skills/releases/tag/product-prototyping--v0.2.1): a prototype context may hold the built page `architecture/architecture.html`.

## [0.5.0] - 2026-11-17

### Added

- `dev-environment` plugin: skills that keep the machine you develop on in working order. It starts with `reclaiming-docker-disk-space`, which frees a full Docker disk. Install with `claude plugin install dev-environment@theultimate-dev` or `npx skills add theultimate-dev/skills/skills/dev-environment`.
- A skill may now ship shell scripts in its `scripts/` directory, for work that has to run the same way every time. Decision record 0021 sets the rules: bash only, no runtime to install, and a dry run for anything that deletes.

### Changed

- Plugins released with this version:
  - `dev-environment` [0.1.0](https://github.com/theultimate-dev/skills/releases/tag/dev-environment--v0.1.0): first release, with `reclaiming-docker-disk-space`, which frees a full Docker disk by removing unused data older than an age you pick, after a dry run.

## [0.4.2] - 2026-11-09

### Added

- Evaluations for the `product-prototyping` plugin under `evaluations/product-prototyping/`: a scenario catalog for the five skills and the two gates, a script that builds reproducible workspaces with real git history for one invented app, and a grader that checks files, IDs, statuses and commits on disk. A controls command proves the grader tells a good end state from one with a named fault. No agent trials have run yet.
- The `product-prototyping` evaluations also grade that a build commits step by step in the right commit convention, that one approval carries through to a finished build, and that a build stops for an uncommitted change only the person can settle.

### Changed

- Plugins released with this version:
  - `product-prototyping` [0.2.0](https://github.com/theultimate-dev/skills/releases/tag/product-prototyping--v0.2.0): approving a bet now starts its build, which runs on its own and commits each step until there is something to try.

## [0.4.1] - 2026-11-08

### Changed

- Plugins released with this version:
  - `product-design` [0.4.0](https://github.com/theultimate-dev/skills/releases/tag/product-design--v0.4.0): `curating-design-systems` keeps a project's design home to four layout rules and checks that every page's references resolve inside it.

## [0.4.0] - 2026-11-08

### Added

- Decision 0018 adds `curating-design-systems` to product-design as its seventh skill and extends decision 0006, which stays unchanged. Decision 0019 lets two skills ship the same template, with the validator keeping the copies identical.
- The validator checks mirrored templates: a file listed in its mirror list must have a byte-identical copy in the other skill, and both files must exist. The first pair is the design-tree check that `building-html-prototypes` and `curating-design-systems` ship. `AGENTS.md` asks a change to a mirrored template to update each skill's description of it in the same commit.
- Decision 0020 packages the prototype loop as a category of its own, `product-prototyping`, and lets mirrored templates cross plugins.
- The `product-prototyping` plugin, for prototypes that try ideas and keep or remove them, with five skills from setting up the context to closing a bet. Its mirrored templates, some shared with `product-context`, are listed in the validator's mirror list.

### Changed

- Working notes in `specifications/` stay out of git.
- Plugins released with this version:
  - `foundations` [0.2.2](https://github.com/theultimate-dev/skills/releases/tag/foundations--v0.2.2): `decision-records` places and links the supersession lines in a record's head, and dates a record written after the choice by the day it was agreed.
  - `product-context` [0.2.0](https://github.com/theultimate-dev/skills/releases/tag/product-context--v0.2.0): `structuring-product-context` restructures a prototype context into the full profile when its graduation trigger fires.
  - `product-prototyping` [0.1.0](https://github.com/theultimate-dev/skills/releases/tag/product-prototyping--v0.1.0): first release, with five skills for a prototype's context beside its code and a loop that frames an idea, shapes a bet, builds it, and keeps or removes it.

## [0.3.3] - 2026-10-25

### Added

- Agent-trial fixtures for native platform surfaces in `evaluations/product-design/`. They are seven projects for Harbor, a fictional backup watcher:
  - a macOS menu-bar panel;
  - an Android widget;
  - a web dashboard;
  - a brief that names no platform;
  - the same brief with a macOS app's code;
  - a brief that mixes a panel and a web page;
  - the panel's chosen direction, with its sketch and notes, ready for a handoff.

  They come with the trial tasks and rubric, and with a script that lists each tool call that may reach outside a trial's run folder or uses a tool a trial may not use, such as an installed skill, so a reader can void the trials that did.

### Changed

- Plugins released with this version:
  - `product-design` [0.3.0](https://github.com/theultimate-dev/skills/releases/tag/product-design--v0.3.0): `exploring-visual-directions` gives a native platform surface placements at real scale and one shared platform frame, `building-html-prototypes` embeds a system font or symbol set only when its license allows and starts from that frame, and UX flows and handoffs carry the native variant through to engineering.

## [0.3.2] - 2026-10-24

### Added

- Decision 0016 lets `building-html-prototypes` share files as a design tree and amends the one-file clause of decision 0006, which stays unchanged. Decision 0017 records that the prototype checks ship as browser-only templates rather than scripts; the design-tree check is the first.
- Evaluation fixtures for `building-html-prototypes` in `evaluations/product-design/`: a broken and a clean design tree for the tree check, two fictional projects for agent trials, and the commands to rerun them.
- Fixtures for the interaction harness and page slices in `evaluations/product-design/`: a filter panel with and without a click-propagation bug, its six harness checks, a checks file that reuses the harness's internal names, a page of visibility cases with its checks, and a long page in labeled bands.
- Harness checks for the hosted render of the clean design tree in `evaluations/product-design/`: they follow the entry page to its view under `/a/b/` and read a shared token, with a negative control that publishes only the view and a stage at the wrong prefix, which the checks report as an HTTP 404. A publish-set run shows the tree check catching a file that only a stylesheet loads.
- A native-scene fixture for `building-html-prototypes` in `evaluations/product-design/`: a desktop window drawn at a fixed scale, with harness checks that a 320 px frame shows no horizontal page scroll while the scene scrolls inside its own container, and a control whose scene widens the page.

### Changed

- Plugins released with this version:
  - `product-design` [0.2.0](https://github.com/theultimate-dev/skills/releases/tag/product-design--v0.2.0): `building-html-prototypes` builds design trees that share a project's design files, checks them with browser-only templates for the tree, scripted interactions and long pages, checks a tree reviewers open through a host, and draws native surfaces at the device's own scale.

## [0.3.1] - 2026-10-23

### Changed

- Plugins released with this version:
  - `foundations` [0.2.1](https://github.com/theultimate-dev/skills/releases/tag/foundations--v0.2.1): `release-process` cuts a release on a `main` that takes changes only through pull requests, with the release commit in a pull request merged with a merge commit and the tags on that commit once it reaches `main`.

## [0.3.0] - 2026-10-20

### Added

- `product-context` plugin, for skills that keep a long-running product's whole context in a Markdown repository apart from the code: requirements, architecture, decisions, and a roadmap of bets that the `product-engineering` loop builds. Its six skills set up the repository or adopt your documents, curate the requirements, design the architecture, plan versions and milestones, shape bets for the loop, and fold each merged bet back in. Decision 0013 records why the product's context gets a category of its own, and decision 0014 records how `product-engineering` implements its bets.
- Evaluation scenarios for `product-context`: nine trials, from adopting over-stuffed product documents to closing a bet and auditing for drift, using a fictional product.
- Six scenarios in the `product-engineering` catalog for bets: intake and import, the appetite circuit breaker, a context change at G2, drift after the pin, the hand-back, and a check that work items without a bet behave as before.

### Changed

- Plugins released with this version:
  - `product-context` [0.1.0](https://github.com/theultimate-dev/skills/releases/tag/product-context--v0.1.0): its first release, six skills that keep a long-running product's context in a Markdown repository next to the code, from adopting your documents to shaping bets and folding each merged bet back in.
  - `product-engineering` [0.2.0](https://github.com/theultimate-dev/skills/releases/tag/product-engineering--v0.2.0): the loop builds a bet from a product context repository, read at its pinned commit and kept within its appetite, and hands the result back.

## [0.2.1] - 2026-10-14

### Added

- A plugin can have a README of its own, the page GitHub shows at `skills/<category>/`, with its images and their HTML sources in `visuals/<category>/`. Decision 0015 records the layout, and the validator checks that every link and image in the README resolves.
- `scripts/render_visuals.py` renders the visuals in `visuals/<category>/` from their HTML sources to PNG, in The Ultimate Dev's dark and light themes, so a plugin README's images can be regenerated when the plugin changes.

### Changed

- Plugins released with this version:
  - `harness-engineering` [0.1.1](https://github.com/theultimate-dev/skills/releases/tag/harness-engineering--v0.1.1): a page of its own on GitHub, with how `marginal-gains` works from one session to the next and every install route, tested; the plugin's homepage now points there.

## [0.2.0] - 2026-10-14

### Added

- `harness-engineering` plugin, for skills that improve the harness your agents run on: instruction files, skills, memory, hooks and permissions, repository checks, and your own prompts. It starts with `marginal-gains`. Decision 0012 records why the harness gets a category of its own rather than joining `prompt-engineering`.

### Changed

- Plugins released with this version:
  - `harness-engineering` [0.1.0](https://github.com/theultimate-dev/skills/releases/tag/harness-engineering--v0.1.0): first release, with `marginal-gains`: at the end of a session, two or three small harness changes ranked by the session's evidence and your goals, followed up across sessions in a ledger.
  - `prompt-engineering` [0.4.0](https://github.com/theultimate-dev/skills/releases/tag/prompt-engineering--v0.4.0): `improving-prompts` has notes for Claude Haiku 5.5, including effort and what changed from prompts written for Haiku 4.5.

## [0.1.3] - 2026-09-30

### Changed

- Plugins released with this version:
  - `prompt-engineering` [0.3.0](https://github.com/theultimate-dev/skills/releases/tag/prompt-engineering--v0.3.0): `improving-prompts` has notes for GPT-6 Astra and GPT-6.1 Sol, and covers the whole GPT-6 family in one section.

## [0.1.2] - 2026-09-29

### Added

- Evaluation scenarios for the `release-process` option that releases the root with every component release, with a script that builds a throwaway marketplace to run them in and a script that runs the release workflow's checks on a tag locally.

### Changed

- Plugins released with this version:
  - `foundations` [0.2.0](https://github.com/theultimate-dev/skills/releases/tag/foundations--v0.2.0): `release-process` can release the root with every component release, so a marketplace's Latest release always names the newest plugin versions, and its components workflow template can enforce that.

## [0.1.1] - 2026-09-29

### Changed

- Plugins released with this version:
  - `foundations` [0.1.1](https://github.com/theultimate-dev/skills/releases/tag/foundations--v0.1.1): `release-process` explains correctly why a plugin's release can show as Latest before the first marketplace release.
  - `prompt-engineering` [0.2.0](https://github.com/theultimate-dev/skills/releases/tag/prompt-engineering--v0.2.0): `improving-prompts` has notes for Grok 4.7, GPT-6 Sol and Luna, and Claude Opus 5.5 and Sonnet 5.5.
- Every plugin release now also releases the marketplace, with at least a patch bump, so the Latest release on GitHub always names the newest plugin versions. Its notes list each plugin released with its new version and a link to that plugin's release. Decision 0011 records the rule.
- `scripts/validate.py` requires this changelog to link every plugin release made after the first marketplace release, and refuses a link to a plugin release that does not exist.
- The release workflow refuses a plugin tag unless the marketplace release at the same commit lists that plugin release.

## [0.1.0] - 2026-09-28

### Added

- Plugin marketplace with four plugins, one per category: `foundations`, `product-design`, `product-engineering`, and `prompt-engineering`. Claude Code and Copilot CLI install a category as one plugin, and each plugin carries its own version and changelog.
- Product-engineering evaluation guide with lifecycle diagrams, a runnable fixture and grader, and behavioral scenarios for interviews, real app verification, per-lens review recall, PR categorization, merge safety, and stacked PRs.
- Decision log in `decisions/` recording why the repository and its release process are shaped the way they are.
- `scripts/validate.py` and a CI workflow that enforce the repository rules on every push and pull request, including a changelog per plugin whose newest release matches the plugin's version.
- Release workflow for tags on `main`:
  - A `vX.Y.Z` tag publishes a marketplace release, with that version's section of this changelog as notes. It is marked Latest.
  - A `<plugin>--vX.Y.Z` tag publishes that plugin's release: the section from its changelog, one archive per skill in the plugin, and checksums.
  - Either tag is refused unless `marketplace.json` declares the tag's version.
  - A tag that GitHub did not act on can be released by hand from the Actions tab.

### Security

- Published releases are immutable: their archives, `checksums.txt` and tag cannot change after publication.
- The CI and release workflows run `actions/checkout` pinned to a full commit SHA, and Dependabot proposes updates to it weekly.

[Unreleased]: https://github.com/theultimate-dev/skills/compare/v0.6.5...HEAD
[0.6.5]: https://github.com/theultimate-dev/skills/compare/v0.6.4...v0.6.5
[0.6.4]: https://github.com/theultimate-dev/skills/compare/v0.6.3...v0.6.4
[0.6.3]: https://github.com/theultimate-dev/skills/compare/v0.6.2...v0.6.3
[0.6.2]: https://github.com/theultimate-dev/skills/compare/v0.6.1...v0.6.2
[0.6.1]: https://github.com/theultimate-dev/skills/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/theultimate-dev/skills/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/theultimate-dev/skills/compare/v0.4.2...v0.5.0
[0.4.2]: https://github.com/theultimate-dev/skills/compare/v0.4.1...v0.4.2
[0.4.1]: https://github.com/theultimate-dev/skills/compare/v0.4.0...v0.4.1
[0.4.0]: https://github.com/theultimate-dev/skills/compare/v0.3.3...v0.4.0
[0.3.3]: https://github.com/theultimate-dev/skills/compare/v0.3.2...v0.3.3
[0.3.2]: https://github.com/theultimate-dev/skills/compare/v0.3.1...v0.3.2
[0.3.1]: https://github.com/theultimate-dev/skills/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/theultimate-dev/skills/compare/v0.2.1...v0.3.0
[0.2.1]: https://github.com/theultimate-dev/skills/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/theultimate-dev/skills/compare/v0.1.3...v0.2.0
[0.1.3]: https://github.com/theultimate-dev/skills/compare/v0.1.2...v0.1.3
[0.1.2]: https://github.com/theultimate-dev/skills/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/theultimate-dev/skills/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/theultimate-dev/skills/releases/tag/v0.1.0
