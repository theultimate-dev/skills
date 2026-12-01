# The store and the links

The working folder's files live in one real folder, the store. Each checkout that does not hold the store reaches it through a symbolic link at the folder's place. This file gives the choices behind that layout and the git behaviour each one rests on.

Every fact below was observed on 2026-11-29 with git 2.54.0 (Apple Git-157) and `/bin/bash` 3.2.57 on macOS, in scratch repositories. Linux and Windows were not tested. The script uses only POSIX tools and should behave the same on Linux, but that is untested; on Windows, whether git and the shell create symbolic links at all depends on settings this file does not cover.

## Contents

- Why one store
- The ignore pattern
- Where the store lives
- Absolute link targets
- Recording a name or a store
- What git commands do to the folder
- Files inside the folder that git tracks
- Runs at the same time
- Limits

## Why one store

| Layout | `git worktree remove` | A second worktree sees the files |
|---|---|---|
| A real ignored folder in each checkout | Deletes the folder and its files, without `--force` | No |
| One store, a link in each linked worktree | Deletes the link; the store keeps its files | Yes |

Observed: a worktree holding `specifications/task-y/research.md` in a real ignored folder was removed by `git worktree remove <path>` with no prompt and no `--force`, and the file was gone. An untracked file that is not ignored blocks the same command (`contains modified or untracked files, use --force to delete it`); an ignored one does not. With a link in its place, the removal deleted the worktree and its link, and every file stayed in the store. A file written through the link in one worktree was readable at once through the link in another and in the main checkout, and `git status` was clean in all three.

## The ignore pattern

Write the folder's name anchored and without a trailing slash: `/specifications`.

| Pattern | Real folder in the main checkout | Link in a linked worktree | `docs/specifications/` deeper in the tree |
|---|---|---|---|
| `specifications/` | Ignored | Not ignored: `git status` shows `?? specifications` and `git add -A` stages the link | Ignored |
| `specifications` | Ignored | Ignored | Ignored |
| `/specifications` | Ignored | Ignored | Not ignored |

Observed with `git check-ignore -v`, `git status --short --untracked-files=all` and `git add -A` followed by `git diff --cached --name-only`. A pattern with a trailing slash matches only directories, and git does not treat a symbolic link to a directory as one.

- `git check-ignore -v -- specifications` on a path that does not exist yet answers as it would for a link. Where a real folder stands at the place, git answers for that folder, and `specifications/` matches it; the script then judges the pattern's text and marks its answer as a prediction. Layered rules can make the prediction wrong: with `/specifications` followed by `!/specifications/`, the negation matched the real folder, so the dry run warned, but not the link, which git ignored. After a real run the script reports git's answer for the link itself.
- Paths through the link are outside git's view: `git check-ignore` and `git add` on `specifications/<file>` in a linked worktree fail with `pathspec ... is beyond a symbolic link`.
- Each checkout reads the `.gitignore` of its own branch. A branch made before the pattern was committed showed the link as untracked until it merged the change. The script tells that case apart, by reading the main checkout's committed `.gitignore`, and names merging or rebasing as the fix rather than a second edit on the branch.
- `.git/info/exclude` lives in the repository's common git directory (`git rev-parse --git-path info/exclude` in a linked worktree named the main checkout's file), so one line there ignored the link in every worktree of that clone. Other clones do not see it.

## Where the store lives

**Default: the main checkout's own folder,** `<main checkout>/specifications`. The script finds the main checkout as the first entry of `git worktree list --porcelain -z`, which works from a linked worktree and from any subdirectory, and whose NUL separators keep a path with a newline in one record. It needs no new location, an existing real folder there is already the store, and `git worktree remove` never removes the main checkout.

**Outside the repository,** such as `<parent>/<repository>-specifications`, when:

- the repository is a bare-repository layout. `git worktree list --porcelain -z` then starts with the bare repository followed by a `bare` line, there is no main checkout, and the script asks for `--store`;
- the person removes or re-clones the main checkout routinely;
- the checkout is a submodule, or its git directory is kept apart from it (`git init --separate-git-dir`). There the first record of `git worktree list` names the git directory, not a checkout, so the script cannot find the main checkout and asks for `--store`. A submodule's store must also lie outside the superproject's checkout: in a test, a store beside the submodule showed in the superproject as `?? components/widget-specifications/`, `git add -A` there staged its draft, and `git clean -fdx -- components/widget-specifications` there deleted it.

Then the main checkout gets a link too, and its real folder's files move into the store on the person's yes. The script refuses, before it changes anything:

- a store that is a linked worktree's root or inside one, since removing that worktree would delete it;
- a store inside the git directory, or inside the real folder it is about to replace;
- a store inside the main checkout other than its own folder of that name, or inside the current checkout or a submodule's superproject, since git would see its files there and `git add -A` would stage them;
- a store that is itself a symbolic link, or a file;
- a store path whose parent folder does not exist, which is usually a typo, or that contains a newline.

It resolves the store's parent on disk, following links and `..` as the file system does, so a `..` that follows a link leads to the folder that holds the link's target. It compares the store and its ancestors with each of the folders above by identity (`test -ef`), because on a file system that ignores case `LINKED` and `linked` are the same folder, and bash's `pwd -P` keeps the spelling it was given.

## Absolute link targets

The script writes the store's absolute path as the link's target.

- `git worktree move` moved a worktree with an absolute link, and the link still worked. The same move broke a link whose target was written relative to the worktree's parent folder, because the worktree's depth changed.
- Moving the main checkout broke the absolute links in its worktrees, and broke the worktrees themselves: git needed `git worktree repair <worktree>` run from the moved main checkout. After the repair, the script in the worktree showed the broken link and the replacement, stopped with exit 3, and with `--relink` replaced it with a link to the store's new place.
- A link written by hand with a relative target that resolves to the store is accepted as correct.

When the store moves on its own, record the new place with `git config --local working-folder.store <new path>` (or pass `--store` if none was recorded), then run the script with `--relink` in each checkout. It replaces the link whether its old target is gone or still exists, and the old target's files stay where they are. A link whose target equals the recorded store while the store is missing is not replaced: the script stops and asks for the store to be restored or its new place recorded.

## Recording a name or a store

A non-default name or store is recorded with `git config --local working-folder.name` and `working-folder.store`. The local config lives in the common git directory: a value written from a linked worktree was read in the main checkout, also with `extensions.worktreeConfig` set to true. Nothing machine-specific is committed. The script refuses a `--name` or `--store` that differs from the recorded value and prints the command to change it.

## What git commands do to the folder

| Command | In a linked worktree (a link) | In the main checkout (the store) |
|---|---|---|
| `git worktree remove <path>` | Deletes the link; the store's files stay | Not applicable: the main checkout cannot be removed this way |
| `git clean -fd` | Keeps the link | Keeps the store |
| `git clean -fdx` or `git clean -fdX` | Deletes the link; the store's files stay | **Deletes the store and every file in it** |
| `git clean -fdx -e /specifications` | Keeps the link | Kept the store, with `/specifications` alone and with `*.md` also ignored |
| `git clean -fdX -e /specifications` | Deletes the link | **Deletes the store**: `-X` removes only ignored files, and `-e` adds an ignore rule |
| `git clean -fdX -e '!/specifications'` | Keeps the link | Kept the store with `/specifications` alone, but **deleted it** with `*.md` also ignored: the negation re-includes the folder, and the files in it are still ignored |
| `git stash push --all`, then `git stash pop` | Takes the link away and restores it | Takes the store's files out of the working tree until the pop |
| `git add -A` | Stages nothing in the folder, with the pattern above | Stages nothing in the folder |
| `git add -f specifications` | Stages the link itself | Stages every file in the folder |

Each `git clean` row was a real run in a fresh scratch repository, checked by whether a file in the store survived, and each `git clean -n` beforehand listed exactly what the real run removed. Recreate a deleted link by running the script again. A store deleted by `git clean` is not in git and cannot be restored from it. In the checkout that holds the store, run `git clean -n` with the same options first and read the list for `specifications/`; `-x` with `-e /specifications` kept the store in the layouts tested, and no `-X` form is safe to rely on, since another ignore rule can reach the files inside. A store outside the repository is out of reach of both.

## Files inside the folder that git tracks

An ignore pattern does not affect a file git already tracks: a tracked `specifications/plan.md` kept showing as modified after `/specifications` was added. `git ls-files -- ':(literal)specifications'` lists such files, and the script refuses to touch a folder that has any. On a file system that ignores case, as macOS's does by default, `work` and `Work` are the same folder, and git tracked `Work/file` while `git ls-files -- work` printed nothing; the script then asks git with `:(literal,icase)`, which finds it. `git rm -r --cached specifications` stops tracking them and leaves them on disk, where the next commit records their removal; the audit decides first what they hold.

## Runs at the same time

Two runs that move files into one store at once could race: one run's planned destination folder could become another run's symbolic link between the check and the move. The script takes a lock, a folder named `working-folder.lock` in the common git directory, so one run at a time changes the store from any checkout of the clone. It takes the lock before it reads the recorded name and store, so a second run that asks for a different store gets the conflict before it moves anything. It releases the lock when it exits or is interrupted; a run that was killed outright leaves it, and the next run names the lock and the `rm -r` that removes it. Just before and just after each move the script checks that the destination's parent is a real folder inside the store, and stops with exit 4 if not. It runs `mv` from inside that folder with the file's name relative to it, so the move goes into the folder it checked even if the folder's path is swapped for a link while `mv` runs: in a test that swapped it inside `mv`, the move failed, the file stayed where it was, and the run stopped with exit 4.

Other programs writing to the store, or another clone with the same external store, are outside the lock, and nothing the script can check closes every gap: in a test where another process renamed the destination folder out of the store during `mv`, the file went with the folder, and the script could only report that it was no longer in place. A migration therefore needs a store that nothing else writes to while it runs; the script's messages say where files are only on that condition.

## Limits

- Names and paths containing a newline are not supported. The script refuses them in arguments, in the recorded values and in the store's resolved path, which can gain one through a link, because bash drops a trailing newline when it reads a path back.
- Tested with a submodule and with a clone made by `git init --separate-git-dir`, each from its own checkout. Linked worktrees of either, and other layouts with a separate git directory, are untested.
- Nothing else may write to the store during a migration (above).
- Linux and Windows are untested.
