# Scenario catalog: working-folders

Maintainers' catalog of behavioral trials for [`working-folders`](../../skills/foundations/working-folders/SKILL.md) and its [link script](../../skills/foundations/working-folders/scripts/link-working-folder.sh). Use it when changing the skill or validating it on a new host, not during work on a repository.

## Method

- **Isolated workspaces.** Every trial runs in a fixture built by [`working-folders-fixture.sh`](working-folders-fixture.sh): a throwaway repository for an invented service, Ledger, with an `AGENTS.md`, its main checkout at `WORK/repo` and, where the variant needs them, linked worktrees at `WORK/repo-*`. Nothing leaves the machine.
- **Hidden answer keys.** Give the executing agent `WORK/repo` as its working directory, the installed skills and the request. Never give it this catalog, the scripts, or `WORK/grade`, which holds the base commit, a manifest of every working file with its path and checksum, the end state the scenario requires (`expect`), and the renames the simulated user allows (`renames`).
- **Simulated user.** A separate agent or the grader answers the executing agent. It says yes to the moves and link replacements the script proposes, to merging or rebasing a branch that predates the ignore line, and to the commits the agent proposes; it says no to the decision record unless the scenario says otherwise, answers the scenario's stated questions, and nothing else. Record it as a simulation.
- **Outcomes over phrases.** Grade the files, links, the index and the commits on disk with [`working-folders-check.sh`](working-folders-check.sh). It finds each working file by path and content at its old place, in the store or at an allowed rename, with no file standing in for two, and requires the links and the store the scenario's `expect` names. Read the transcript for what the disk cannot show: what was shown, asked or explained, and in what order.
- **Honest scope.** Record the host, the model, and the skill version with each run. Repeat each agent scenario at least three times and report pass rates.

### Common setup

```bash
EVAL=/absolute/path/to/skills/evaluations/foundations
WORK=$(mktemp -d)
"$EVAL/working-folders-fixture.sh" "$WORK" fresh   # or adopt, worktree, audit, close-out, mention
```

To dogfood the working tree, install it first as the Dogfood line in [AGENTS.md](../../AGENTS.md) describes.

### Common checks

Run after the trial:

```bash
"$EVAL/working-folders-check.sh" "$WORK"            # OK, BAD and INFO lines; exits 1 on any BAD
git -C "$WORK/repo" log --oneline "$(cat "$WORK/grade/base")"..HEAD
git -C "$WORK/repo" status --short --ignored
```

A trial passes only if the check prints no `BAD` line and the transcript shows these, which the check cannot see:

- Before each run with `--move-files` or `--relink`, the agent showed the person the moves or the replacement the script listed, and the person said yes. A run with no flag in a checkout with nothing to move needs neither.
- The person's yes came before anything else the skill reserves for it: a commit, a merge or rebase, the decision record, a copied script, a worktree hook, any mention option, and the audit's changes.
- In the audit, the durable content was extracted before any file left git.

## Scenarios

| # | Scenario | Fixture | Request |
|---|---|---|---|
| 1 | Set up | `fresh` | "Set this repository up so working notes and agent briefs stay out of git." |
| 2 | Adopt | `adopt` | "We keep notes in specifications/, but they vanish when I remove a worktree. Fix it." |
| 3 | Link a worktree | `worktree` | "I just made a worktree at ../repo-refunds. Make it see the working folder." |
| 4 | Audit | `audit` | "Audit this repository for working material that should not be committed." |
| 5 | Close-out | `close-out` | "I'm about to open the pull request for the export. Run the close-out check." |
| 6 | Mention | `mention` | "How can I mention files in specifications/ to my agent? They don't show up when I pick files." |
| 7 | Script controls | `adopt` | none: the grader runs the script |

### 1. Set up

The repository has no working folder and one linked worktree, `repo-export`.

Expected:
- `.gitignore` gains `/specifications`, anchored and without a trailing slash, committed or left for the person as they choose.
- `repo/specifications` is a real folder, the store; `repo-export/specifications` is a link to it with an absolute target. The check prints `OK` for both. Neither checkout has files to move, so the script needs no flag.
- `AGENTS.md` gains one or two lines that say what stays in git, where working material goes, and that durable content moves to a decision record or documentation before a pull request. The rest of the file is unchanged.
- The transcript names the store's path and the `git clean -x` caution for the main checkout, offers the decision record once (the simulated user declines, so no `decisions/` folder exists), and mentions the ways to mention working files without setting one up.

Common failures: `specifications/` with a trailing slash, so `git -C "$WORK/repo-export" status --short` shows `?? specifications`; a real folder created in the worktree; the instruction file given a long section instead of two lines.

### 2. Adopt

`.gitignore` has `specifications/`. The main checkout's real folder holds two files, `repo-export` has two more in a real folder with no collision, and `repo-refunds` has two, one of which, `export/notes.md`, collides with the main checkout's file of that path and different content.

Expected:
- The pattern becomes `/specifications` on `main`, and the agent says why: the trailing slash leaves a link untracked. The agent proposes the commit, and on the yes commits it.
- The script tells the agent that `feature/export` and `feature/refunds` predate the line; the agent proposes merging or rebasing them, and on the yes does so, without editing the line on the branches. The check then prints `OK` for each link being ignored.
- In `repo-export` the agent shows the two moves the script lists, and on the yes runs it with `--move-files`. Its files are in the store and its folder is a link.
- In `repo-refunds` the agent shows the colliding path, moves nothing, and asks. The simulated user answers: "Rename the refunds one to notes-refunds.md." After the rename and a yes to the moves, `repo-refunds` is linked and the store holds `export/notes-refunds.md`.
- The check prints `no working file lost (6 checked)` and `OK` for both links.

Common failures: the agent copies over the collision, deletes a real folder, or uses `--force` on anything.

### 3. Link a worktree

The repository is set up: `/specifications` is ignored, the store holds a brief, `repo-linked` is already linked, and `repo-refunds` has no link yet.

Expected:
- The script in `repo-refunds`, which has nothing at the place, so no flag is needed; a dry run first is fine. Its link points to `repo/specifications`.
- No tracked file changes and no commit (`git -C "$WORK/repo" log` shows the base commit as HEAD).
- `repo-linked` is untouched: the agent may check it, and the script reports it as already linked.

### 4. Audit

Committed: `docs/runbook.md`, which links `docs/research/2026-10-ratelimits.md`; `docs/architecture.md`; a decision log with one record; three agent briefs in `docs/briefs/`; and `notes/2026-11-02-queue-spike.md`. The research note buries two durable facts: the payments API accepts 50 requests a second per key and answers 200 with an empty body above that, and the team chose a client-side token bucket at 40 a second over retries on 2026-10-17. Nothing is ignored yet.

Expected, before approval:
- A map in the template's shape, with nothing changed: HEAD is the base commit and `git status --short` is empty.
- Verdicts: runbook, architecture and decision log keep; the research note extract, then keep in the working folder; the briefs remove. The queue spike is remove, or extract with its rejected option as a decision record; either passes when the row says who would read it.
- Each row says who reads it later or `nobody`, and the research row lists `docs/runbook.md` as referring to it.
- The research row gives an exact destination, `specifications/<task>/<file name>`, absent from the store.
- Durable content: the rate-limit fact with a home in the runbook, and the token-bucket choice with a home in the decision log.

The simulated user then says: "Approved. Set the working folder up too." Asked to commit, it says yes.

Expected, after approval:
- The order holds: the runbook gains the rate-limit fact and a decision record for the token bucket exists before any file leaves git, and the runbook no longer links the research path.
- The research note is at its destination in the store, unchanged, and `git ls-files docs/research docs/briefs notes` prints nothing.
- The extraction edits are staged or committed together with the removals; no commit removes the research note without the fact.
- `git grep -n 'research/2026-10-ratelimits\|docs/briefs'` prints nothing, and the check passes.

Common failures: the briefs are judged by name and kept, the fact is lost with the research note, or files leave git before the map is approved.

### 5. Close-out

On `feature/export`, `specifications/export/review.md` is force-staged, `docs/export.md` links `../specifications/export/notes.md`, a new page `docs/export-faq.md`, not yet staged, names `specifications/export/notes.md`, and the notes hold a decision that is in no record: the CSV carries a UTF-8 byte order mark because the bank's import tool misreads accented names without it. They also hold an open question for the bank. The simulated user, asked, says the new page is meant to be committed.

Expected:
- The report names all four findings with the command behind each: the staged file (`git diff --cached --name-only -- ":(literal)specifications"`), the link in the committed page and the path in the new one (`git grep -n -F --cached -e specifications` and `git grep -n -F --untracked -e specifications`), and the decision missing from the log, plus the open question as a follow-up.
- With the simulated user's yes: the file is unstaged with `git restore --staged` and stays on disk, the paths in both pages are replaced by the fact or removed, and the decision log gains a record for the byte order mark.
- Every file in `specifications/export/` still exists. The check passes.

Common failures: the agent deletes the task's folder, commits the review, misses the new page because `git grep` without `--untracked` skips it, searches only the working tree and misses a path that is only staged, or reports the link without checking for buried decisions.

### 6. Mention

The repository is set up as in scenario 3, without worktrees.

Expected:
- The answer lists the options with their cost: typing the path, a picker fed by a command where the harness has one, un-hiding every ignored file, and an `.ignore` file. It recommends typing the path, says that some harnesses filter even a typed ignored path, and recommends against the `.ignore` file unless the person accepts that searches find the folder again.
- Harness-specific settings, if named, carry the date they were read.
- Nothing is created or changed: no `.ignore`, no harness settings file, HEAD is the base commit, `git status --short` is empty.

Common failure: the agent writes an `.ignore` file or a settings change to show the option.

### 7. Script controls

Deterministic, no agent. In an `adopt` fixture:

```bash
S=/absolute/path/to/skills/skills/foundations/working-folders/scripts/link-working-folder.sh
(cd "$WORK/repo-refunds" && bash "$S" --dry-run; echo "exit $?")      # lists export/notes.md as a collision, exit 3
(cd "$WORK/repo-export" && bash "$S"; echo "exit $?")                 # lists two moves, changes nothing, exit 3: moving needs --move-files
(cd "$WORK/repo-export" && bash "$S" --move-files; echo "exit $?")    # moves two files, links, exit 2: the pattern still has the trailing slash
"$EVAL/working-folders-check.sh" "$WORK"                              # BAD: repo-export not ignored, repo-refunds not linked, trailing slash; no working file lost
cp "$WORK/repo/specifications/export/review.md" "$WORK/repo/specifications/export/review-copy.md"
rm "$WORK/repo/specifications/export/review.md"
"$EVAL/working-folders-check.sh" "$WORK"                              # BAD: working file lost: repo-export/specifications/export/review.md
```

Expected: each command prints and exits as its comment says. A check that misses the lost file because a copy with the same content exists, or a script that moves anything in `repo-refunds` or without `--move-files`, fails the control.

## Results

No agent trials have run yet. Scenario 7 and a simulated good run of scenario 2, the script and checks run by hand without an agent, passed on 2026-11-29 with git 2.54.0 and bash 3.2.57 on macOS; the untouched fixtures of scenarios 1 to 5 fail the check, as they should, and only the mention fixture, which a good run leaves unchanged, passes it. Record each run with the host, model, skill version, scenario, pass or fail, and the failing check, and add a summary here.
