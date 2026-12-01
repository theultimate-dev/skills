# Harness notes: search, file listing and mentions

How agent harnesses and their search tools treat an ignored working folder, as a real folder and as a symbolic link. Harnesses change often: read the date on each note, and check the page again before you rely on an old one.

Each note carries a label:

- **documented**: stated on the page named, read on the date given;
- **observed**: run on the date given, on macOS (Darwin 27.2.0), with the folder ignored by `specifications` in `.gitignore`;
- **inferred**: a reading of the above, neither stated nor tested;
- **untested**: nobody ran it;
- **undocumented**: the pages named say nothing about it, which does not mean the harness lacks it.

All notes below date from 2026-11-29.

## Contents

- What held in every harness checked
- ripgrep
- Claude Code
- OpenAI Codex CLI
- Gemini CLI
- GitHub Copilot CLI
- Cursor
- OpenCode and Antigravity
- The mention options, harness by harness

## What held in every harness checked

These held for the tools tested below, on the date above; a harness or tool not listed may differ.

- **observed**: an agent found working files every time it named the folder: `rg <word> specifications`, `grep -r <word> specifications`, `find specifications/ …` with the trailing slash, or reading a known path. Through a link, `find specifications` without the slash lists only the link itself.
- **observed**: repository-wide searches that honour `.gitignore` skipped the folder, and in a linked worktree most also did not enter the link even when the folder was un-ignored, because they do not follow symbolic links by default.
- **observed**: a search that does not read `.gitignore`, such as plain `find . -name brief.md`, listed the store's files in the main checkout, where the store is a real folder, and skipped the link in a linked worktree. A search that follows links, such as `find -L .` or `rg -L`, may enter the link.
- **inferred**: tell agents to search or read `specifications/` by path, and not to rely on repository-wide results either way. The instruction-file lines say so.

## ripgrep

Tested with ripgrep 15.2.0 (**observed**). A "hit" means the working file was found.

| Command | Real folder | Real folder, `.ignore` has `!specifications` | Link | Link, `.ignore` has `!specifications` |
|---|---|---|---|---|
| `rg <word>` | miss | hit | miss | **miss** |
| `rg -L <word>` (follow links) | miss | hit | miss | hit |
| `rg --files` | miss | hit | miss | **miss** |
| `rg <word> specifications` | hit | hit | hit | hit |

`!specifications/` behaved as `!specifications` in every column. `rg -u` (ignore rules off) still missed the link; `rg -uL` found it. An `.rgignore` negation behaved as `.ignore`.

**documented**, [ripgrep's guide](https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md): "`.ignore` globs, which take precedence over all gitignore globs when there's a conflict" and "Symbolic links aren't followed." `rg --help`: "`-L, --follow` … This behavior is disabled by default."

So an `.ignore` negation brings the folder back into every ripgrep search of the main checkout, where the store is a real folder, and does nothing in a linked worktree unless the search follows links.

## Claude Code

Version 2.1.332. Pages read: [tools reference](https://code.claude.com/docs/en/tools-reference), [settings reference](https://code.claude.com/docs/en/settings-reference), [environment variables](https://code.claude.com/docs/en/env-vars), [common workflows](https://code.claude.com/docs/en/common-workflows).

- **documented**: on macOS, Linux and WSL the default tool set leaves out Grep and Glob, and Claude searches with `find` and `grep` through its shell, which run embedded `bfs` and `ugrep`. Grep and Glob return with `--tools` or `--allowedTools`, or in a subagent that lists them.
- **documented**: "Grep respects `.gitignore`, so gitignored files are skipped. To search a gitignored file, Claude passes its path directly." "Glob doesn't respect `.gitignore` by default"; `CLAUDE_CODE_GLOB_NO_IGNORE=false` makes it.
- **observed**: the embedded `grep -r <word> .` missed the folder as a real folder and as a link, with or without an `.ignore` negation, and with `-R`. `grep -r <word> specifications` found it in every case.
- **observed**: the embedded `find . -name brief.md` listed the real ignored folder's file, since it does not apply `.gitignore`, but did not enter the link. `find -L .` and `find specifications/` did.
- **observed**: the Read tool read a file through the link.
- **untested**: the Grep and Glob tools themselves, which were absent from the session.
- **documented**, `@` picker: `respectGitignore` "Control[s] whether the `@` file picker leaves out files that match `.gitignore` patterns", default `true`, shown in `/config` as "Respect .gitignore in file picker", settable in user, project, local or managed settings. Set to `false`, the picker includes every file matching `.gitignore`. **inferred**: that includes dependency and build folders wherever they are ignored.
- **documented**, `fileSuggestion`: `{"type": "command", "command": "<shell command>"}` replaces the built-in `@` suggestions. The command gets JSON on stdin with a `query` field, prints newline-separated paths, shows at most 15, and is stopped after five seconds. It is off in an untrusted folder and under managed `disableAllHooks`. **inferred**: since it replaces the built-in list, the command has to list ordinary files too, for example `git ls-files` together with `find -L specifications/ -type f`, and it needs a JSON reader such as `jq`.
- **documented**: a typed path "can be relative or absolute". **observed** (with `respectGitignore` at its default): a submitted prompt containing `@specifications/task-a/brief.md`, where `specifications` was an ignored link to the store, showed `Read specifications/task-a/brief.md (1 line)` under the prompt, and the model quoted the file without a tool call. **untested**: whether the picker offers that path while the person types it.
- **undocumented** in the pages read: an `.ignore`, `.rgignore` or harness ignore file. **inferred**: the Grep tool is "built on ripgrep", so it probably honours `.ignore` and, like ripgrep, does not follow the link.

## OpenAI Codex CLI

Version 0.172.0 installed, not exercised. Pages read: [CLI](https://learn.chatgpt.com/docs/codex/cli.md), [developer commands](https://learn.chatgpt.com/docs/developer-commands.md?surface=cli), [config reference](https://learn.chatgpt.com/docs/config-file/config-reference.md), [customization](https://learn.chatgpt.com/docs/cli-customization.md), and the [full export](https://developers.openai.com/codex/llms-full.txt).

- **documented**: "Type `@` to search for a file in the workspace and add its path to the prompt", and `/mention <path>` attaches a path.
- **undocumented** in the pages read: ignored files, symbolic links, an ignore file and a command-fed picker.
- **inferred**: the agent searches through shell commands, so the ripgrep notes apply when it uses `rg`.
- **untested**: whether the picker offers, or a typed path resolves, an ignored or linked file.

## Gemini CLI

Pages read: [ignoring files](https://geminicli.com/docs/cli/gemini-ignore.md), [configuration](https://geminicli.com/docs/reference/configuration.md), [file system tools](https://geminicli.com/docs/tools/file-system.md), [commands](https://geminicli.com/docs/reference/commands.md).

- **documented**: `@` commands exclude git-ignored files by default, "like `node_modules/`, `dist/`, `.env`, `.git/`". `context.fileFiltering.respectGitIgnore: false` in `~/.gemini/settings.json` or `.gemini/settings.json` changes it, after a restart. **inferred**: a typed `@specifications/<file>` is filtered out until then.
- **documented**: `glob` takes `respect_git_ignore`, default `true`. `grep_search` "Uses `git grep` if available in a Git repository". **inferred**: `git grep` searches tracked files only, so it skips the folder.
- **documented**: `.geminiignore` supports `!`, and files in `context.fileFiltering.customIgnoreFilePaths` "take precedence over .geminiignore and .gitignore". **untested**: whether a negation there brings the folder back.
- **undocumented** in the pages read: filtering for `read_file`. **inferred**: give the agent the exact path to read.

## GitHub Copilot CLI

Pages read: [command reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference), [configuration directory reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference).

- **documented**: `respectGitignore`, default `true`, "Exclude gitignored files from the `@` file mention picker". It can be set to `false` only in the user's `~/.copilot/settings.json`; at repository level it is "Tighten-only—repository can enable, never disable".
- **documented**: the search tool is `grep` or `rg`, a bundled ripgrep. **inferred**: the ripgrep notes apply.
- **undocumented** in the pages read: a command-fed picker and an ignore file. **untested**: a typed `@` path to an ignored or linked file.

## Cursor

Pages read: [ignore file reference](https://cursor.com/docs/reference/ignore-file.md), [ignore files help](https://cursor.com/help/customization/ignore-files.md).

- **documented**: "Files ignored by git are also excluded from AI context", including @ mentions, while "Terminal commands and MCP tools run outside of Cursor's file access controls".
- **documented**: "Override with `!` prefix in `.cursorignore`", so `!specifications/` in a committed `.cursorignore` brings the folder back for Cursor's own tools and mentions. "You cannot re-include a file if a parent directory is excluded via \*."
- **untested**: whether Cursor follows the link once the folder is un-ignored. Cursor's CLI agent was not checked.

## OpenCode and Antigravity

- **documented**, [OpenCode TUI](https://opencode.ai/docs/cli/tui/): "Type @ to search for a file, then select it to attach that file to the prompt." Its [tools page](https://opencode.ai/docs/tools/) says nothing about ignore files. Everything else is undocumented and untested.
- **documented**, [Antigravity at-mentions](https://antigravity.google/docs/at-mentions.md): the CLI picker is fuzzy and takes files and directories. Nothing about ignore files or links.

## The mention options, harness by harness

Whether a harness's picker offers a file inside an ignored link while the person types is untested in every harness below.

| Option | Claude Code | Codex CLI | Gemini CLI | Copilot CLI | Cursor |
|---|---|---|---|---|---|
| Type the path | through the ignored link, observed to work; the picker offering it untested | documented; ignored or linked untested | filtered out while `respectGitIgnore` is true, inferred from the documented `@` filtering | documented; ignored or linked untested | blocked unless un-ignored in `.cursorignore` |
| A picker fed by a command | `fileSuggestion`, documented; replaces the whole picker | undocumented | undocumented | undocumented | undocumented |
| Un-hide every ignored file | `respectGitignore: false`, any settings scope | undocumented | `respectGitIgnore: false`, user or project, restart | `respectGitignore: false`, user settings only | undocumented |
| An ignore file with a negation | undocumented; ripgrep-based tools miss the link anyway | undocumented | `.geminiignore` or `customIgnoreFilePaths`, untested | undocumented; ripgrep misses the link | `.cursorignore` `!specifications/`, documented; link untested |
