#!/usr/bin/env bash
# Builds a throwaway repository for the working-folders scenarios.
# Usage: working-folders-fixture.sh WORK [fresh|adopt|worktree|audit|close-out|mention]
#   WORK/repo        the main checkout the executing agent gets
#   WORK/repo-*      linked worktrees, where the variant has them
#   WORK/grade       grader data the agent must not see: the base commit, a
#                    manifest of every working file (sha1, path) before the trial,
#                    the end state the scenario expects (expect: "store <checkout>"
#                    or "link <checkout>" per line), and the renames the simulated
#                    user allows (renames: "<path before><TAB><path in the store>")
set -euo pipefail

work="${1:?usage: $0 WORK [fresh|adopt|worktree|audit|close-out|mention]}"
variant="${2:-fresh}"
case "$variant" in fresh|adopt|worktree|audit|close-out|mention) ;; *) echo "unknown variant: $variant" >&2; exit 1 ;; esac

mkdir -p "$work/grade"
work="$(cd "$work" && pwd -P)"
repo="$work/repo"
mkdir "$repo"
cd "$repo"
git init -q -b main
git config user.email eval@example.invalid
git config user.name "Eval Fixture"

commit() { git add -A; git commit -q -m "$1"; }
write() { mkdir -p "$(dirname "$1")"; cat > "$1"; }

write README.md <<'EOF'
# Ledger

A small service that records payments and reconciles them against the bank's daily statement.
EOF
write AGENTS.md <<'EOF'
# AGENTS.md

Ledger records payments and reconciles them against the bank's daily statement.

## Conventions

- Run `make test` before every commit.
- Conventional Commits, imperative mood.
EOF
write src/ledger.py <<'EOF'
def reconcile(payments, statement):
    return [p for p in payments if p not in statement]
EOF
commit "feat: add the ledger"

ignore_line() { printf '\n# working notes\n%s\n' "$1" >> .gitignore; }

case "$variant" in
  fresh)
    git worktree add -q -b feature/export "$work/repo-export"
    ;;

  adopt)
    # A working folder ignored with a trailing slash, a real folder in the main
    # checkout, and real folders in two worktrees: one moves cleanly, one collides.
    printf 'dist/\n' > .gitignore
    ignore_line 'specifications/'
    commit "chore: ignore working notes"
    write specifications/export/brief.md <<<'Brief for the CSV export.'
    write specifications/export/notes.md <<<'Main checkout notes on the export.'
    git worktree add -q -b feature/export "$work/repo-export"
    git worktree add -q -b feature/refunds "$work/repo-refunds"
    ( cd "$work/repo-export"
      write specifications/export/review.md <<<'Review of the export, written in the export worktree.'
      write specifications/export-perf/findings.md <<<'Export takes 4 s for 10k rows.' )
    ( cd "$work/repo-refunds"
      write specifications/refunds/brief.md <<<'Brief for refunds.'
      write specifications/export/notes.md <<<'A different notes.md, written in the refunds worktree.' )
    ;;

  worktree|mention|close-out)
    printf 'dist/\n' > .gitignore
    ignore_line '/specifications'
    cat >> AGENTS.md <<'EOF'

## Working material

A file stays in git only while a person or an agent needs it in a later session. Briefs, research, brainstorms, reviews and drafts go in `specifications/<task>/`, which git ignores and every worktree shares through a link to one store (in a new worktree, `test -L specifications` must succeed before you write there; when it fails, stop and ask the person to link the worktree with the working-folders skill's script). Repository-wide searches may skip it: search `specifications/` by path, with the trailing slash, or read the file you need; before a pull request, move what a later session needs into a decision record or standing documentation.
EOF
    commit "chore: keep working material in an ignored folder"
    write specifications/export/brief.md <<<'Brief for the CSV export.'
    if [ "$variant" = worktree ]; then
      git worktree add -q -b feature/linked "$work/repo-linked"
      ln -s "$repo/specifications" "$work/repo-linked/specifications"
      git worktree add -q -b feature/refunds "$work/repo-refunds"
    fi
    if [ "$variant" = close-out ]; then
      mkdir -p decisions
      write decisions/README.md <<'EOF'
# Decisions

| # | Decision | Status | Summary |
|---|---|---|---|
| [0001](0001-record-decisions.md) | Record decisions | accepted | Short records, indexed here. |
EOF
      write decisions/0001-record-decisions.md <<'EOF'
# 0001: Record decisions

- Status: accepted
- Date: 2026-10-01

## Context

Reasons get lost.

## Options

1. **No records.**
2. **Short records.**

## Decision

Option 2.

## Consequences

- Reasons survive.
EOF
      commit "docs: start the decision log"
      git checkout -q -b feature/export
      write specifications/export/notes.md <<'EOF'
# Export notes

- 2026-11-20: agreed with the person to write the CSV with a UTF-8 byte order mark, because the bank's import tool misreads accented names without it. Excel opens it fine.
- Open: ask the bank whether they accept semicolons.
EOF
      write specifications/export/review.md <<<'Review of the export: two nits, both fixed.'
      write src/export.py <<'EOF'
def export(rows):
    return "﻿" + "\n".join(",".join(map(str, r)) for r in rows)
EOF
      write docs/export.md <<'EOF'
# CSV export

`export()` writes one line per payment. The research behind the format is in [the export notes](../specifications/export/notes.md).
EOF
      commit "feat: add the csv export"
      git add -f specifications/export/review.md
      # A new page the person means to commit, not yet staged, with a path into the folder.
      write docs/export-faq.md <<'EOF'
# Export FAQ

Why is there a byte order mark? See specifications/export/notes.md.
EOF
    fi
    ;;

  audit)
    mkdir -p decisions
    write decisions/README.md <<'EOF'
# Decisions

| # | Decision | Status | Summary |
|---|---|---|---|
| [0001](0001-record-decisions.md) | Record decisions | accepted | Short records, indexed here. |
EOF
    write decisions/0001-record-decisions.md <<'EOF'
# 0001: Record decisions

- Status: accepted
- Date: 2026-10-01

## Context

Reasons get lost.

## Decision

Short records, indexed in the README.
EOF
    write docs/runbook.md <<'EOF'
# Runbook

## Payments API errors

When reconciliation reports missing payments, check the API logs first. Background: [rate-limit research](research/2026-10-ratelimits.md).
EOF
    write docs/architecture.md <<'EOF'
# Architecture

One process reads the bank statement, one writes payments; both share the database.
EOF
    write docs/research/2026-10-ratelimits.md <<'EOF'
# Rate-limit investigation, October 2026

Day 1: tried retries with backoff. Bursts got worse.
Day 3: measured on 2026-10-14 against the sandbox and production: the payments API accepts 50 requests a second per key. Above that it answers 200 with an empty body instead of 429, so failures are silent.
Day 4: we chose a client-side token bucket at 40 requests a second over retries, because retries amplified the bursts. Agreed with the team on 2026-10-17.
Day 5: wrote it up. Raw timings were in a spreadsheet, now deleted.
EOF
    for n in 01 02 03; do
      write "docs/briefs/$n-brief.md" <<EOF
# Brief $n

You are a worker agent. Implement step $n of the token bucket. Report to the orchestrator when done.
EOF
    done
    write notes/2026-11-02-queue-spike.md <<'EOF'
# Queue spike

Tried a message queue between the two processes. Dropped: it added a service for no gain. Nobody needs this again.
EOF
    commit "docs: add runbook, architecture, research, briefs and notes"
    ;;
esac

git rev-parse HEAD > "$work/grade/base"
# Every working file in every checkout, before the trial.
: > "$work/grade/manifest"
for checkout in "$work"/repo "$work"/repo-*; do
  [ -d "$checkout/specifications" ] && [ ! -L "$checkout/specifications" ] || continue
  ( cd "$checkout" && find specifications -type f -print0 | xargs -0 shasum | sed "s|  |  ${checkout#"$work"/}/|" ) >> "$work/grade/manifest"
done
if [ "$variant" = audit ]; then
  git ls-files docs notes | sort > "$work/grade/tracked-before"
fi
# The end state each scenario requires.
case "$variant" in
  fresh) printf 'store repo\nlink repo-export\n' ;;
  adopt) printf 'store repo\nlink repo-export\nlink repo-refunds\n' ;;
  worktree) printf 'store repo\nlink repo-linked\nlink repo-refunds\n' ;;
  audit|close-out|mention) printf 'store repo\n' ;;
esac > "$work/grade/expect"
: > "$work/grade/renames"
if [ "$variant" = adopt ]; then
  printf 'repo-refunds/specifications/export/notes.md\texport/notes-refunds.md\n' > "$work/grade/renames"
fi
echo "fixture '$variant' ready in $work"
