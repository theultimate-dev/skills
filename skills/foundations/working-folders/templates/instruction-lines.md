# Instruction-file lines

Add one of these to `AGENTS.md`, or to `CLAUDE.md` when that is the file the repository uses, under a heading that fits the file, such as `## Working material` or the section that already lists conventions. Replace `specifications` with the folder's name when it differs. Keep it to these lines: every session loads the file. The search sentence matters: an agent that searches the whole repository may miss working files. Commit the lines on the default branch, with the person's yes, so every new worktree has them.

## When the repository has a copy of the script

```markdown
A file stays in git only while a person or an agent needs it in a later session. Briefs, research, brainstorms, reviews and drafts go in `specifications/<task>/`, which git ignores and every worktree shares through a link (run `bash scripts/link-working-folder.sh` in a new worktree before writing there; if it stops, show the person what it printed and rerun with the flag it names only on their yes). Repository-wide searches may skip it: search `specifications/` by path, with the trailing slash, or read the file you need; before a pull request, move what a later session needs into a decision record or standing documentation.
```

Change `scripts/link-working-folder.sh` to the path the copy has. A fresh clone has no record of a non-default name or store, so the command in the lines carries what such a clone needs:

- With a folder name other than `specifications`, add `--name <folder>` to the command, such as `bash scripts/link-working-folder.sh --name drafts`.
- With a store outside the repository, add after the command: `; a new clone's first run also needs --store <a folder outside the repository>, chosen by the person`. The store's path is particular to one machine, so it stays out of the committed lines.

## When it has none

```markdown
A file stays in git only while a person or an agent needs it in a later session. Briefs, research, brainstorms, reviews and drafts go in `specifications/<task>/`, which git ignores and every worktree shares through a link to one store (in a new worktree, `test -L specifications` must succeed before you write there; when it fails, stop and ask the person to link the worktree with the working-folders skill's script). Repository-wide searches may skip it: search `specifications/` by path, with the trailing slash, or read the file you need; before a pull request, move what a later session needs into a decision record or standing documentation.
```

A hand-written link can point at the wrong place and still pass `test -L`, so the line leaves linking to the script, which checks the store and the folder before it writes. A real folder created in its place would be lost with the worktree.
