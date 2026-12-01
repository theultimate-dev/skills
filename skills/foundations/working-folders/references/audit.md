# The audit

The audit answers one question for every committed file that might be working material: will a person or an agent need it in a later session? It ends in a map the person approves, and only then changes the repository. Most of the work is reading; budget for it.

## Contents

- Finding the candidates
- Judging a file
- Durable content buried in working files
- The map
- Carrying it out
- Worked example

## Finding the candidates

Start from the tree, not from a guess. Useful passes:

- **Names.** `git ls-files | grep -iE 'brief|research|finding|review|brainstorm|draft|spike|scratch|notes?|wip|todo|plan|handoff|retro|grade|trial'`, and names carrying a date or a sequence number (`2026-11-03-…`, `v2-draft`, `-old`).
- **Folders.** Planning or spec folders (`docs/specs/`, `docs/plans/`, `rfcs/`, `proposals/`), and folders named after one task or one branch.
- **History.** `git log --format='%h %ad %s' --date=short -- <path>` shows a file written once and never touched again, which is typical of material that served one piece of work. A file changed with every release is usually standing documentation.
- **Size.** `git ls-files -z | xargs -0 du -k | sort -rn | head -30` points at large reports and pasted logs.
- **The instruction file and the decision log.** What they say a folder is for tells you whether its files are meant to stay.

Read every candidate before you judge it. A name proves nothing: a file called `notes.md` may be the only record of how to run the project.

## Judging a file

Give each file, or each group of files sharing a fate, one verdict:

| Verdict | When | What happens |
|---|---|---|
| **Keep** | A later session needs it as it is: standing documentation, a decision, a record a kept file cites, or the record of open work that the repository's own process keeps in git, such as an open work item's spec or plan | Nothing |
| **Extract, then keep in the working folder** | It served one piece of work but holds something durable, or the person still wants it at hand. A brief, research or review for work that is still open belongs here too: the work reads it from the working folder | The durable part moves to its home; the file leaves git and moves to its destination in the working folder |
| **Remove** | Nobody will read it again, and history is enough | `git rm`; history keeps it |
| **Undecided** | You cannot tell, for example whether the work a brief serves is still open | Nothing, until the person answers the row's question and gives it one of the verdicts above |

For each row, write two facts that justify the verdict:

- **Who reads it in a later session, and for what.** "An agent changing the release workflow reads it to learn why tags are pushed three at a time." When the honest answer is nobody, write `nobody`.
- **What refers to it.** `git grep -n -F -e '<file name>'` across tracked files, plus links in the instruction file, READMEs and decision records. A file that a kept file cites keeps that link working, so either it stays or the citing file changes in the same step.

Group files that share a fate (a task's brief, findings and review) into one row, so the map stays readable. Split a group when one file in it differs.

## Durable content buried in working files

Working files often hold the one sentence that explains a choice. Look for:

- a decision and its reason ("we chose X because Y failed under Z"): it goes to the decision log;
- a constraint or a measured fact ("the API rate-limits at 50 requests a second", "the build needs 6 GB"): it goes to standing documentation or the instruction file;
- a procedure someone will repeat (how to reproduce a bug, how to seed data): it goes to standing documentation;
- an open follow-up: it goes to an issue, or to the record of the work that is still open.

Name each one in the map with the source file, a quote or a summary of a line, and its proposed home. The home is the person's call when the repository has no obvious one.

## The map

Fill `templates/audit-map.md` in this skill's directory and show it in the conversation; it changes nothing in the repository. After the person approves it, and only once the working folder is set up, save the approved map there, such as `specifications/audit/<YYYY-MM-DD>-audit-map.md`: it is working material too. Its rows are the candidates only; a file that merely refers to one appears under References to fix. Show it before changing anything, and say how many files and how many bytes each verdict covers (`wc -c`, since `du` rounds small files up to a block).

Every file that moves gets its exact destination, `<folder>/<task>/<file name>`, using the repository's folder name (`git config --local --get working-folder.name`, else `specifications`). Two sources with the same file name need different destinations. Before you show the map, check that each destination is unique in the map and absent from the store, a broken link included: `test -e <destination> || test -L <destination>` must fail for each. Rename the destination, not the store's file, when one is taken.

The person approves the map as a whole or row by row, and may change a verdict, a home or a destination; their edits are the plan. An undecided row changes nothing until they answer it.

## Carrying it out

Work in this order, so nothing durable is lost and no link breaks on the way:

1. **Extract.** Write each piece of durable content into its home: a new decision record through the repository's own process, a paragraph in the documentation, a line in the instruction file, an issue. Quote or summarise; do not move whole working files into standing documentation.
2. **Fix references.** Change every link to a file that leaves git, so it points at the new home or is removed.
3. **Move kept working files out of git, one file at a time,** to the destination the map gives. The example handles regular files. Check that the source is not a symbolic link, check again that the destination is absent and that its folder resolves on disk inside the store, record the file's bytes, move without overwriting, confirm the bytes arrived, and only then take the file out of the index:

   ```bash
   src=docs/research/2026-10-ratelimits.md
   dst=specifications/ratelimits/2026-10-ratelimits.md
   if test -L "$src"; then echo "symbolic link: $src"
   elif test -e "$dst" || test -L "$dst"; then echo "taken: $dst"
   else
     store=$(cd -P specifications && pwd -P)
     mkdir -p "$(dirname "$dst")"
     parent=$(cd -P "$(dirname "$dst")" && pwd -P)
     case "$parent/" in
       "$store"/*)
         before=$(cksum < "$src")
         if mv -n "$src" "$dst" && test ! -e "$src" && [ "$(cksum < "$dst")" = "$before" ]; then
           git rm -q --cached -- "$src" && echo "moved: $dst" || echo "moved, but still in the index: $src"
         else echo "move not confirmed: $src"; fi ;;
       *) echo "outside the store: $parent" ;;
     esac
   fi
   ```

   The checksum is of the file as it is on disk, which can differ from the committed blob when `.gitattributes` converts line endings. Each message other than `moved:` stops the work for that file; ask the person before going on:
   - `symbolic link:`. Nothing was moved. A relative link reads something else once it moves, so ask the person whether to move what it points to instead, rewrite it, or keep it committed.
   - `taken:` or `outside the store:`. Nothing was moved; a folder inside the store is a link to somewhere else. Choose another destination with the person.
   - `move not confirmed:`. If `$src` is still there, nothing moved. If `$src` is gone and `$dst` differs, something else changed it: put it back with `mv -n "$dst" "$src"`, and `git status --short` should then show no change to `$src`.
   - `moved, but still in the index:`. The file is at `$dst`, intact. Run `git rm --cached -- "$src"` again once the cause is fixed, or undo with `mv -n "$dst" "$src"`.

   In a linked worktree the folder is the link, so the files land in the store. The script must have linked the checkout first; a real folder there would be deleted with the worktree. If the work is interrupted, `git status --short` shows which files are already staged as deleted, and each of those is at its destination.
4. **Remove the rest.** `git rm -r -- <path>`.
5. **Stage the extraction and the reference fixes** with `git add -- <file>` for each edited file, so the commit that removes the working files also carries what was taken from them. A commit of only the staged deletions would drop the research without adding the fact.
6. **Check.** `git status --short` shows only the intended deletions and edits, all staged; `git grep -n -F -e '<removed name>'` finds nothing; each moved file is at its destination; and the repository's own checks pass.
7. **Commit with the person's yes,** in the steps the repository's conventions call for, on the default branch or the branch they name. A commit that removes files says in its message where their durable content went.

History keeps every removed file: `git log --diff-filter=D --name-only` finds it and `git show <commit>^:<path>` reads it.

## Worked example

A repository has `docs/research/2026-10-ratelimits.md` (a two-week investigation), `docs/briefs/` with five agent briefs, and `docs/runbook.md`.

| Files | Verdict | Read later by, for what | Referred to by | Durable content |
|---|---|---|---|---|
| `docs/runbook.md` | keep | On-call engineers, every incident | `README.md` | — |
| `docs/research/2026-10-ratelimits.md` → `specifications/ratelimits/2026-10-ratelimits.md` | extract, then keep in the working folder | Nobody as a whole | `docs/runbook.md` line 40 | "The upstream API allows 50 requests a second per key; bursts above it fail silently": into `docs/runbook.md`. The choice of a token bucket over retries: a decision record |
| `docs/briefs/*.md` (5 files) | remove | Nobody | nothing | — |

The research row's destination is `specifications/ratelimits/2026-10-ratelimits.md`, which is absent from the store. After approval: the fact goes into the runbook and the choice into a decision record, the runbook's link to the research is replaced by the new paragraph, the research file moves to its destination, the briefs are removed, the edits are staged with the removals, and the commit waits for the person's yes.
