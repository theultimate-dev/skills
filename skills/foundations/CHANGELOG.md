# Changelog

All notable changes to the `foundations` plugin are documented in this file. Changes to the marketplace and the repository around it are in the [root changelog](../../CHANGELOG.md).

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/),
and this plugin adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Releases are tagged `foundations--vX.Y.Z`.

## [Unreleased]

## [0.3.0] - 2026-12-01

### Added

- `working-folders` skill: keeps briefs, research, reviews and drafts out of git and still within reach. It adds the rule to your `AGENTS.md` or `CLAUDE.md`, ignores one working folder (`specifications/` by default, or the one your repository already uses), and keeps its files in one store outside every linked worktree: by default the main checkout's own folder, which every other checkout reaches through a symbolic link, so removing a worktree no longer deletes them. A bundled script links a checkout, with a dry run. It links an empty checkout on its own; moving an existing folder's files into the store waits for `--move-files`, and replacing a link for `--relink`, which the skill uses only on your yes. It stops before any change on a collision, on tracked files, on a link inside the folder that would change, and on a store inside a worktree, the git directory, a submodule's superproject or anywhere else in the main checkout than its own folder, and it tells a missing ignore line from a trailing slash or a branch that predates the line. The skill also audits what is already committed into a keep, extract or remove map you approve before anything changes, with an exact destination for each file it moves; checks a piece of work before its pull request, including new files and symbolic links; tells agents to search the working folder by its path, since repository-wide searches may skip it; and explains the ways to mention working files to your agent, with dated notes on what each harness documents and what was tested, setting none of them up without your yes.

## [0.2.2] - 2026-11-08

### Fixed

- `decision-records` says where the supersession lines go in a record's head (after Date, before Deciders), writes them as links between the two records, adds a clause naming the successor to the old record's index summary, and dates a record written after the choice by the day the person agreed to it, with a line saying so.

## [0.2.1] - 2026-10-23

### Fixed

- `release-process` now covers a `main` that accepts changes only through pull requests, such as one behind a ruleset: the release commit goes in a pull request merged with a merge commit, and the tags go on the commit that reaches `main`. Its preflight no longer rules that branch out.

## [0.2.0] - 2026-09-29

### Added

- `release-process` can release the root with every component release, so the Latest release of a plugin marketplace or another catalog always names the newest component versions and links to their releases. A new reference covers when the option fits, the root bump (at least a patch), the notes format, the order to push tags in, catching up releases that skipped the root, and a check to add to a project's own validator. Setting up independent versions now asks whether to adopt it.
- The components workflow template can refuse a component tag unless the root release in the same commit lists it. Set `ROOT_FOLLOWS_COMPONENTS` to `"true"` to turn the check on; it is off by default, and component pre-releases are exempt.

## [0.1.1] - 2026-09-29

### Fixed

- `release-process` explains why a component release shows as Latest before the first root release: GitHub falls back to the newest tag date until a release is marked Latest. It no longer blames a missing `--latest=false` for that.

## [0.1.0] - 2026-09-28

### Added

- Two skills: `decision-records` keeps a project's decision log, `release-process` keeps its changelog and cuts tagged releases.
- `release-process` also handles repositories whose components, such as packages or plugins, are versioned independently. Each component gets its own changelog and `name--vX.Y.Z` tags, and one release commit can release several components. A second workflow template releases both root `vX.Y.Z` tags and component tags, and can be run by hand for a tag GitHub skipped.

[Unreleased]: https://github.com/theultimate-dev/skills/compare/foundations--v0.3.0...HEAD
[0.3.0]: https://github.com/theultimate-dev/skills/compare/foundations--v0.2.2...foundations--v0.3.0
[0.2.2]: https://github.com/theultimate-dev/skills/compare/foundations--v0.2.1...foundations--v0.2.2
[0.2.1]: https://github.com/theultimate-dev/skills/compare/foundations--v0.2.0...foundations--v0.2.1
[0.2.0]: https://github.com/theultimate-dev/skills/compare/foundations--v0.1.1...foundations--v0.2.0
[0.1.1]: https://github.com/theultimate-dev/skills/compare/foundations--v0.1.0...foundations--v0.1.1
[0.1.0]: https://github.com/theultimate-dev/skills/releases/tag/foundations--v0.1.0
