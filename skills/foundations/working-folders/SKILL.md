---
name: working-folders
description: "Sets a git repository up to keep working material out of git and still within reach: records the rule in AGENTS.md or CLAUDE.md, gives briefs, research, reviews and drafts one ignored folder (specifications/ by default) whose files live in one store that every other checkout reaches through a symbolic link, so git worktree remove deletes only the link, audits what is already committed into an approved keep, extract or remove map, runs a close-out check before a pull request, and explains the options for mentioning ignored files to an agent. Ships a bash script that links a checkout, with a dry run, and moves files or replaces a link only with an explicit flag. Use when the user asks where working notes or agent briefs should go, wants research or drafts out of git, lost ignored files when a worktree was removed, asks to link a new worktree to the working folder, asks to audit committed working material, or is finishing work before a pull request."
license: MIT
---

# Working folders

A file stays in git only while a person or an agent needs it in a later session. Standing documentation, decisions and code meet that test. Briefs, research, brainstorms, reviews, findings and drafts serve one piece of work and then go stale: committed, they cost every agent context when it searches the tree, and a stale one misleads the agent that finds it. They still need a place where the work can find them again.

This skill gives a repository that place: one ignored working folder, grouped by task, whose files live in one store outside every linked worktree. By default the store is the main checkout's own folder; each checkout that does not hold the store reaches it through a symbolic link, so every worktree sees the same files and removing a worktree removes only its link. It also audits what is already committed, checks a piece of work before its pull request, and explains how the person can mention working files to their agent.

## What a set-up repository looks like

```
<main checkout>/
├── .gitignore                  has the line /specifications
├── AGENTS.md                   one paragraph: what stays in git, where working material goes
└── specifications/             the store: a real folder, ignored
    ├── <task>/                 one folder per piece of work
    │   ├── brief.md
    │   └── research.md
    └── <another task>/

<linked worktree>/
└── specifications -> <main checkout>/specifications     an ignored symbolic link
```

With a store outside the repository, the main checkout holds a link too. Three git facts shape the layout, each tested in [references/store-and-links.md](references/store-and-links.md):

- `git worktree remove` deletes ignored files without `--force`. A real working folder inside a worktree goes with the worktree, and a second worktree never sees it. A link is deleted as a link; the store keeps its files.
- The ignore pattern has no trailing slash. `specifications/` matches only real folders, so a link of that name shows as untracked and `git add -A` stages it. Anchor it, `/specifications`, so a folder of the same name deeper in the tree stays tracked.
- The link's target is absolute. It survives `git worktree move`, where a relative target breaks. When the main checkout or the store moves, the links break, and the script replaces each broken link when it is run with `--relink`.

## Choose the mode

| The person wants | Mode |
|---|---|
| The rule and the folder in a repository, or to fix one that has a working folder already | [Set up](#set-up) |
| A new or existing worktree to see the working folder | [Link a worktree](#link-a-worktree) |
| To know which committed files are working material and what to do with them | [Audit](#audit) |
| To finish a piece of work, or open a pull request | [Close-out check](#close-out-check) |
| To pick or mention working files in their agent | [Mentioning working files](#mentioning-working-files) |

## The script

[scripts/link-working-folder.sh](scripts/link-working-folder.sh) links one checkout to the store. It needs bash 3.2 or newer, git 2.36 or newer and the usual tools, and runs from anywhere inside the main checkout or a linked worktree:

```bash
bash <this skill's directory>/scripts/link-working-folder.sh --dry-run
```

Without arguments it uses the folder name `specifications` and the main checkout's own folder as the store. `--name <folder>` and `--store <path>` choose others. The script records a non-default value in the clone's local git config (`working-folder.name`, `working-folder.store`), which every worktree of that clone reads, so later runs there need no arguments. Another clone has no record and needs the same arguments again.

It accepts a folder name made of letters, digits, `.`, `_`, `-` and inner spaces, starting with a letter, a digit, `.` or `_`, and not `.git`. A store's parent folder must exist, and the store must lie outside every linked worktree, outside the git directory and outside the folder it replaces; inside the repository, only the main checkout's own folder of that name can be the store. The script resolves the path on disk and compares folders by identity, so a different spelling of the same folder, such as another letter case or a path through a link, counts as that folder. Names and paths with a newline are not supported. A recorded name or store meets the same rules as an argument, and the script refuses anything else before it changes anything. A lock in the git directory, taken before the recorded name and store are read, lets one run at a time change the store; a second run stops and says which process holds it.

What it does with the place where the link goes:

| It finds | It does without a flag | With the flag |
|---|---|---|
| Nothing | Creates the store when it is missing, then the link | |
| The correct link | Nothing | |
| An empty real folder | Replaces it with the link | |
| A real folder with files | Lists every move and stops (exit 3) | `--move-files`: moves each file into the store, removes the emptied folders, links |
| A link to anything but the store, including a broken link | Shows the replacement and stops (exit 3) | `--relink`: replaces the link; what it pointed to stays put |
| A link to the store, but the store is missing | Stops: restore the store or record where it went | |
| A path that exists both in the folder and in the store | Lists the paths and stops, even with `--move-files` | |
| A symbolic link inside the folder that would read something else after the move, or that points into this checkout | Lists the links and stops, even with `--move-files` | |
| Tracked files in the folder, here or in the main checkout's store | Stops: audit them first | |
| A file | Stops | |

It never deletes or overwrites a file. It checks each destination just before and just after each move, and stops when the destination changed. It relies on nothing else writing to the store during a migration. The dry run prints the same plan, and the ignore status the link will have, without changing anything; where a real folder stands at the place, that status is a prediction, and the real run reports git's answer for the link.

| Exit | Meaning |
|---|---|
| 0 | Done, or nothing to do |
| 1 | Wrong arguments, an unusable name or store, or git failed. Nothing was changed, except when creating the store or the link failed after a non-default name or store was recorded; a rerun reuses that record |
| 2 | Done, but the ignore pattern needs attention. The message names the fix: add the line, drop the trailing slash, remove a negation, or merge the default branch into a branch that predates the line |
| 3 | Stopped for the person before changing anything. The message names what to decide and the flag, if any, to rerun with |
| 4 | Stopped partway through moving files. The files not yet moved are still in the folder, and the moved ones are in the store, provided nothing else wrote to the store. Fix what the message names, then run the command it prints, which works from any directory |

A run that is interrupted, by a signal or a full disk, can leave the same states as exit 4: the store's location recorded (it is written before the first move), some files in the store and the rest in the folder, or the folder emptied but not yet a link. Rerunning the same command finishes the job in each case, because files already in the store no longer count as moves; an interrupted move prints that command, with absolute paths. If a run was killed, its lock can remain; the next run names it and the command that removes it.

## Set up

### 1. Find what the repository already has

Look before you change anything, and adopt what is there:

- **An ignored working folder.** Read `.gitignore` and the instruction file (`AGENTS.md`, `CLAUDE.md`) for a folder kept for working notes, such as `specifications/`, `.work/` or `notes/`. Confirm with `git check-ignore -v -- <folder>`. A folder the repository already ignores for this purpose keeps its name, when the script accepts it: pass `--name <folder>` once. A name it does not accept, such as one with `#` or `*`, needs renaming first, with the person's yes. Otherwise the name is `specifications`.
- **Real folders in checkouts.** Run `git worktree list` and look in each checkout for a real folder of that name (`test -d <checkout>/<folder> && ! test -L <checkout>/<folder>`). The script moves their files into the store on the person's yes.
- **Tracked working material.** `git ls-files -- <folder>` and a look through the tree for briefs, research and drafts. Tracked files in the folder block the script; anything committed elsewhere is the audit's work. Offer the audit, and set up the rest first if the person wants.
- **A bare-repository layout,** where `git worktree list` shows `(bare)` first and every checkout is a linked worktree. There is no main checkout to hold the store.
- **A submodule,** where `git rev-parse --show-superproject-working-tree` prints the superproject's path, or a git directory kept apart from the checkout, where the first line of `git worktree list` names that git directory.

### 2. Choose the store and say where it is

The default store is the main checkout's own folder, `<main checkout>/specifications`. It needs no new location, a real folder already there stays where it is, and `git worktree remove` never removes the main checkout. Choose a folder outside the repository instead, such as `<parent>/<repository>-specifications`, when the repository has no main checkout (a bare layout) or the person treats the main checkout as disposable; then the main checkout links too. A submodule needs a store outside the superproject's checkout as well: a folder beside the submodule is in the superproject's working tree, where `git add -A` would stage it and `git clean -x` would delete it. The script finds no default store in a submodule or with a separate git directory, and refuses a store inside the checkout or the superproject. Tell the person the store's path and that it lives outside git: its files exist only on this machine and in whatever backs the machine up.

One caution comes with the default: in the checkout that holds the store, `git clean` with `-x` or `-X` can delete the store with every other ignored file. Tell the person to run the same command with `-n` first, which lists what it would remove, and to read the list for `specifications/`. `git clean -fdx -e /specifications` was observed to keep the store in the layouts tested; no `-X` form is safe to rely on. A store outside the repository avoids the question. In a linked worktree these commands delete only the link.

### 3. Write the ignore pattern

Add `/specifications` (the folder's name, anchored, no trailing slash) to `.gitignore`, replacing a `specifications/` line. It belongs on the default branch: each checkout reads the `.gitignore` of its own branch. Propose the commit and make it on the person's yes, together with the instruction lines from step 5 when they are ready, so every new worktree has both.

A branch cut before that commit shows the link as untracked until it merges or rebases, and the script says so and names the branch. Tell the person which branches are affected, and merge or rebase one only on their yes; leave the line alone on the branch itself, where a second edit would only duplicate the change. Until then `git add -A` on that branch would commit the link.

When the person may not change `.gitignore`, the same line in the repository's `info/exclude` file (its path is `git rev-parse --git-path info/exclude`) ignores the link in every worktree of this clone, and in no other clone.

### 4. Link every checkout

Run the script with `--dry-run` in the checkout that holds the store, then in each other checkout. A checkout that needs nothing moved or replaced is linked by the real run with no flag. For a checkout with a real folder of files, or a link that would be replaced, show the person the moves or the replacement the dry run lists, and run with `--move-files` or `--relink` only on their yes. Repeat each dry run just before its real run, because an earlier checkout's moves change the store.

A collision stops the script for that checkout and moves nothing: show the colliding paths, and let the person rename or merge them by hand before you run it again. The same goes for a link inside the folder that the script lists. After the runs, `git status --short` in each checkout lists nothing in the folder, except on a branch that predates the pattern (step 3).

### 5. Put the rule in the instruction file

Add the lines from [templates/instruction-lines.md](templates/instruction-lines.md) to `AGENTS.md`, or to `CLAUDE.md` when that is the file the repository uses; create `AGENTS.md` when it has neither. They say what stays in git, where working material goes, how a new worktree gets its link, and that durable content moves into a decision record or standing documentation before a pull request. Keep it to that one paragraph: every session loads this file. Commit it on the default branch with the person's yes, with the ignore line when you can; uncommitted, it reaches no new worktree.

Offer, in one line, to copy the script into the repository, such as `scripts/link-working-folder.sh`, so the instruction lines can name a command that every clone has. Copy it only on a yes. With a non-default name, the command in the lines carries `--name <folder>`, since a fresh clone has no record of it; with a store outside the repository, the lines say that a clone's first run needs `--store` and the person's choice of place.

### 6. Offer a decision record

The rule is a decision the repository will be asked about again. Offer to record it in the repository's decision log, kept by whatever means it uses, with the options weighed: commit working material, an ignored folder in each checkout, or one store reached through links. Write the record only on a yes.

### 7. Report

List the files changed and whether they are committed, the store's path, each checkout linked and any file moved, warnings the script printed and the branches that still predate the pattern, and what is left: the audit, if committed working material showed up, and the mention question below.

## Link a worktree

Run the script from the new worktree before anything is written to the working folder there, with no arguments once the clone is set up, or with the arguments the instruction lines name. A worktree with nothing at the place is linked at once. When the script stops with exit 3 because files would move or a link would be replaced, show the person what it printed and rerun with the flag it names only on their yes. To check a checkout, `test -L specifications` is true for a link, and the script's dry run says whether the link is correct and ignored.

When the person's worktree tool can run a command after it creates a worktree, they may want the script there. Suggest it once and set it up only on their yes. A hook runs the script without flags, so it links an empty worktree and stops, changing nothing, anywhere else.

`git worktree remove` without `--force` then deletes the link and keeps the store. A worktree that still holds a real working folder loses it on removal; link it first, with the person's yes to the moves.

## Audit

The audit judges what is already committed against the rule, and changes nothing until the person approves its map. Read [references/audit.md](references/audit.md) and fill [templates/audit-map.md](templates/audit-map.md). Show the map in the conversation, which writes nothing to the repository. Once the person has approved it and the working folder is set up, save it there, such as `specifications/audit/<YYYY-MM-DD>-audit-map.md`.

1. **Find the candidates.** Files and folders whose names or contents mark them as serving one piece of work: briefs, research, findings, reviews, brainstorms, drafts, spikes, working notes, plans of finished work, and dated or numbered drafts.
2. **Judge each file, or each group sharing a fate.** Give one verdict: keep committed; extract, then remove from git and keep in the working folder; or remove. Name who would read it in a later session and for what, or say that nobody would. List what refers to it, from `git grep -n -F -e <name>`. A row whose status nobody can tell, such as a brief for work that may still be open, gets `undecided` and a question; it changes nothing until the person answers.
3. **Name buried durable content.** A decision, a constraint, a how-to or a measured fact inside a working file belongs where later sessions look: the decision log, standing documentation, the instruction file, an issue. Name the file it comes from and where it should live.
4. **Give every file that moves an exact destination** in the working folder, `<folder>/<task>/<file name>`, unique across the map, absent from the store, and with a folder that resolves on disk inside the store.
5. **Get the map approved,** row by row if the person wants. Their edits are the plan.
6. **Carry it out in order:** extract the durable content, fix every reference to a file that leaves git, move each kept file to its destination without overwriting anything and check that its bytes arrived, with the steps and recovery in the reference, remove the rest with `git rm`, then stage the extraction edits with the removals. Show `git status --short` and commit only with the person's yes, in the steps the repository's conventions call for. Every removed file stays in history.

## Close-out check

At the end of a piece of work, before its pull request, check three things in the work's checkout and report each with what you ran. Use the recorded folder name: `N=$(git config --local --get working-folder.name || echo specifications)`.

1. **Nothing in the working folder is staged or tracked.** `git diff --cached --name-only -- ":(literal)$N"` and `git ls-files -- ":(literal)$N"` print nothing.
   - A working file listed in the main checkout: `git restore --staged -- <path>` when only staged, `git rm --cached -- <path>` when it is in a commit; the file stays on disk.
   - The folder itself listed in a linked worktree (`A  specifications`) means the link was added with `git add -f`; unstage it the same way. The link stays.
   - The link listed as untracked (`?? specifications`) means the pattern is missing or wrong on this branch: `git check-ignore -v -- "$N"` shows which, and [Set up](#set-up) step 3 has the fix.
2. **What a later session needs has moved into a file that stays.** Read the task's folder, the one named after this piece of work, or ask the person which it is. Each decision made during the work is in the decision log, a fact others will need is in standing documentation, and a follow-up is an issue or a line in the work's record. Move what is missing first, with the person's agreement on where.
3. **No kept file links into the working folder.** Search what is staged and what is on disk, new files included, and list the symbolic links:
   - `git grep -n -F --cached -e "$N"` for the staged versions, and `git grep -n -F --untracked -e "$N"` for the files on disk. The name has no trailing slash, so a relative link to the folder itself, which ends in its name, is found too. Apart from the instruction lines and `.gitignore`, which name the folder itself, read each hit: a path into the folder or to it is a finding.
   - `git ls-files -s | grep '^120000'` for tracked symbolic links, and `git ls-files -o --exclude-standard` for new ones; `readlink` each, and any target inside the folder is a finding.

   Replace each path with the content it pointed to, or remove it. A hit only in the staged version, where the file on disk is already fixed, needs `git add -- <file>` again so the commit carries the fix. A symbolic link into the folder comes out with `git rm --cached -- <path>` and is deleted; its target stays in the store. Such links and paths break for every other clone.

The task's folder stays in the store afterwards. Deleting it is the person's call.

## Mentioning working files

An agent reads a working file when it is given the path, in most harnesses. Repository-wide search and the file picker are another matter. Many tools skip ignored files, which keeps stale material out of searches as the rule wants. Many search tools do not follow symbolic links, so in a linked worktree they may skip the folder even when it is un-ignored. A tool that does not read `.gitignore` can still list the store's files in the main checkout. An agent finds working files by naming the folder: it searches `specifications/`, with the trailing slash, which makes file finders enter the link, or reads a known path. The instruction lines say so.

For the person, explain the options with their cost and let them choose; set up none of them without their yes. Typing the path is the default to recommend. Some harnesses filter even a typed path when it is ignored; the notes below say which, and the option to offer there instead.

| Option | Cost |
|---|---|
| Type or paste the full path, `specifications/<task>/brief.md`, in the mention syntax the harness uses | None to set up. Some harnesses filter ignored paths even when typed |
| A picker fed by a command that lists the folder, where the harness supports one | Setup per harness, and a command to maintain; it may replace the built-in list, so it must list ordinary files too |
| Un-hide every ignored file in the picker | One setting, but the picker then offers every ignored file: dependencies, build output, local secrets |
| A negation such as `!/specifications/` in `.ignore` or the harness's own ignore file | In the main checkout, where the store is a real folder, every search that honours the file finds the working folder again, stale research included. In a linked worktree, tools that do not follow links still miss it, so it often does not help there |

Recommend against the ignore-file negation unless the person accepts that searches will find the folder again. What each harness documents, what was observed and what is untested, with dates and pages, is in [references/harness-notes.md](references/harness-notes.md). Check the harness's current documentation before you set up a picker or a setting from it.

## When you cannot run commands

In a client without a shell or without the repository at hand, hand over the `.gitignore` line, the instruction lines, the script commands to run in each checkout, and the audit map as Markdown, and say plainly that nothing was changed.

## Rules worth keeping in mind

- Working files in the folder are never deleted or overwritten. The script moves them only on the person's yes and only when no path collides; a collision waits for the person. The audit removes only committed files the approved map marks for removal, and history keeps them.
- The audit changes nothing before the person approves the map, and it extracts before it removes.
- Commits, merges and rebases, the decision record, a copied script, a worktree hook and every mention option need the person's yes.
- Keep the instruction file to the lines in the template; the depth lives in this skill.

## References

| Read | When |
|---|---|
| [references/store-and-links.md](references/store-and-links.md) | Choosing the store, the link form and the ignore pattern; moving a repository or a store; what `git worktree remove`, `git clean` and `git stash` do to the folder |
| [references/audit.md](references/audit.md) | Running the audit and carrying out its map |
| [references/harness-notes.md](references/harness-notes.md) | How search, file listing and mentions in a given harness treat ignored files and links, dated |
| [templates/instruction-lines.md](templates/instruction-lines.md) | The lines for `AGENTS.md` or `CLAUDE.md` |
| [templates/audit-map.md](templates/audit-map.md) | The map the audit fills and the person approves |
