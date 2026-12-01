# The Ultimate Dev · Skills

The agent skills I use every day, in the open [Agent Skills](https://agentskills.io) format, grouped into categories you install with one command. They are written for any harness that reads `SKILL.md`: Claude Code, Codex, GitHub Copilot, Grok Build, Pi, Cursor, and others. I switch between several of those daily; this repository is how the same skill follows me across all of them.

A skill is a set of instructions your agent follows with your permissions. Read it before you install it.

## Categories

| Category | Skills | What it covers |
|---|---|---|
| `dev-environment` | [`reclaiming-docker-disk-space`](skills/dev-environment/reclaiming-docker-disk-space/SKILL.md) | The machine you develop on, kept in working order: a full Docker disk cleaned of unused data older than an age you pick, with a dry run first and named volumes left for you to decide. |
| `foundations` | [`decision-records`](skills/foundations/decision-records/SKILL.md) · [`release-process`](skills/foundations/release-process/SKILL.md) · [`working-folders`](skills/foundations/working-folders/SKILL.md) | What every project needs regardless of stack: a decision log that people and agents can read, releases with a changelog and a tag on `main`, and one ignored working folder that every worktree shares, so working material stays out of git and within reach. |
| `harness-engineering` | [`marginal-gains`](skills/harness-engineering/marginal-gains/SKILL.md) | The harness your agents run on, improved one small verified change at a time: instruction files, skills, memory, hooks and permissions, repository checks, and your prompts, ranked by what actually happened in your sessions and by your goals. |
| `product-context` | [`structuring-product-context`](skills/product-context/structuring-product-context/SKILL.md) · [`curating-product-requirements`](skills/product-context/curating-product-requirements/SKILL.md) · [`designing-system-architecture`](skills/product-context/designing-system-architecture/SKILL.md) · [`planning-product-roadmaps`](skills/product-context/planning-product-roadmaps/SKILL.md) · [`shaping-bets`](skills/product-context/shaping-bets/SKILL.md) · [`reconciling-product-context`](skills/product-context/reconciling-product-context/SKILL.md) | A long-running product's whole context in a Markdown repository apart from the code: requirements with permanent IDs, a living architecture with shared contracts, decisions, and a roadmap cut into appetite-bounded bets that the `product-engineering` loop builds, then folded back into the documents. |
| `product-design` | [`guiding-product-discovery`](skills/product-design/guiding-product-discovery/SKILL.md) · [`shaping-product-briefs`](skills/product-design/shaping-product-briefs/SKILL.md) · [`designing-ux-flows`](skills/product-design/designing-ux-flows/SKILL.md) · [`exploring-visual-directions`](skills/product-design/exploring-visual-directions/SKILL.md) · [`curating-design-systems`](skills/product-design/curating-design-systems/SKILL.md) · [`building-html-prototypes`](skills/product-design/building-html-prototypes/SKILL.md) · [`preparing-implementation-handoffs`](skills/product-design/preparing-implementation-handoffs/SKILL.md) | Rough ideas through product/design handoff: requirements, UX, contrasting visual sketches, and refined offline HTML prototypes, with user decisions at milestones. |
| `product-engineering` | [`running-implementation-loops`](skills/product-engineering/running-implementation-loops/SKILL.md) · [`specifying-work-items`](skills/product-engineering/specifying-work-items/SKILL.md) · [`brainstorming-solutions`](skills/product-engineering/brainstorming-solutions/SKILL.md) · [`defining-verification`](skills/product-engineering/defining-verification/SKILL.md) · [`planning-implementation`](skills/product-engineering/planning-implementation/SKILL.md) · [`implementing-plans`](skills/product-engineering/implementing-plans/SKILL.md) · [`verifying-implementation`](skills/product-engineering/verifying-implementation/SKILL.md) · [`reviewing-code-changes`](skills/product-engineering/reviewing-code-changes/SKILL.md) · [`shipping-pull-requests`](skills/product-engineering/shipping-pull-requests/SKILL.md) | Specify by interview, brainstorm and pick an approach, agree how the agent verifies itself, approve the roadmap; then autonomous implementation, real verification in the running app, quick and five-lens review, and one PR per slice, merged by the agent when safe and authorized. |
| `product-prototyping` | [`structuring-prototype-context`](skills/product-prototyping/structuring-prototype-context/SKILL.md) · [`framing-prototype-ideas`](skills/product-prototyping/framing-prototype-ideas/SKILL.md) · [`shaping-prototype-bets`](skills/product-prototyping/shaping-prototype-bets/SKILL.md) · [`building-prototype-bets`](skills/product-prototyping/building-prototype-bets/SKILL.md) · [`closing-prototype-bets`](skills/product-prototyping/closing-prototype-bets/SKILL.md) | A prototype's context beside its code, and a fast loop for each idea: frame it, shape it into a bet you approve, build it with self-verification and an independent review, then try it and keep it or remove it, with history in the app's changelog. |
| `prompt-engineering` | [`improving-prompts`](skills/prompt-engineering/improving-prompts/SKILL.md) | A rough prompt to an engineered one: destination and gap diagnosis, a technique catalog with apply and reject criteria, dated model-family notes, and a copy-paste-ready result with the reasoning behind it. |
| `software-architecture` | [`recovering-built-architecture`](skills/software-architecture/recovering-built-architecture/SKILL.md) · [`evaluating-architecture-risks`](skills/software-architecture/evaluating-architecture-risks/SKILL.md) · [`exploring-architecture-options`](skills/software-architecture/exploring-architecture-options/SKILL.md) · [`simplifying-system-architecture`](skills/software-architecture/simplifying-system-architecture/SKILL.md) · [`drawing-architecture-views`](skills/software-architecture/drawing-architecture-views/SKILL.md) | The architecture of a long-lived application, in any repository: what is really built, a critical look, options, a simpler design, and drawings. Markdown views with Mermaid are the source of truth, each element is tied to evidence, and one built `architecture.html` lets anyone read them. |

Each category is a plugin with its own version and changelog: [`dev-environment`](skills/dev-environment/CHANGELOG.md) · [`foundations`](skills/foundations/CHANGELOG.md) · [`harness-engineering`](skills/harness-engineering/CHANGELOG.md) · [`product-context`](skills/product-context/CHANGELOG.md) · [`product-design`](skills/product-design/CHANGELOG.md) · [`product-engineering`](skills/product-engineering/CHANGELOG.md) · [`product-prototyping`](skills/product-prototyping/CHANGELOG.md) · [`prompt-engineering`](skills/prompt-engineering/CHANGELOG.md) · [`software-architecture`](skills/software-architecture/CHANGELOG.md).

## From an idea to a design handoff

Start with `guiding-product-discovery` for the whole workflow, or invoke any specialist with the context you already have. The coordinator works without subagents; the specialists work without the coordinator. Each skill includes its own references and templates.

The usual sequence is a product brief, UX flows, visual direction briefs, three comparable HTML sketches, a selected and refined prototype, then a product/design handoff. You decide scope, choose a direction after viewing the sketches, and review readiness. Small features can combine documents and skip settled phases; proofs of concept focus on the question they need to answer.

The skills inspect project instructions, existing technology, and design assets. You choose whether existing visual language should be preserved, evolved, or replaced. No production stack is prescribed. Every prototype opens offline. By default it is a single HTML file with embedded CSS, required assets, and minimal JavaScript, and direction sketches stay that way. When the project keeps shared design files such as tokens and component styles, refined prototypes become a design tree instead: pages that link those files by relative path and open from disk while the tree stays together. Font fallbacks and simulated behavior are documented. The handoff prepares engineering planning rather than claiming implementation or deployment is complete.

Example requests (use the invocation syntax your agent supports):

```text
Use guiding-product-discovery to turn my rough idea for a learning journal
into a product/design handoff. Start from this project's instructions.

Use designing-ux-flows to work out filtering and empty-state recovery for
our saved collection. Keep the existing design and agreed product scope.

Use exploring-visual-directions to propose three contrasting directions
for this brief, paying particular attention to typography and spacing.

Use building-html-prototypes to render these three direction briefs as
independent offline HTML sketches with the same content and task.

Use preparing-implementation-handoffs to reconcile this brief, selected
prototype, and feedback into a handoff for engineering planning.
```

Install the category with `claude plugin install product-design@theultimate-dev` after adding the marketplace, or `npx skills add theultimate-dev/skills/skills/product-design`. The routes below explain setup and updates.

## From a work item to merged PRs

`product-engineering` runs one loop for everything from a one-line fix to a new app. You take part at the start; after that the agent works on its own and comes back only for PRs you want to see yourself, or when something changes what you agreed.

| Stage | Skill | Who | What comes out |
|---|---|---|---|
| Start or resume | `running-implementation-loops` | agent | The track for this work item; live state read from open and merged PRs |
| 1. Specify | `specifying-work-items` | you + agent | The agent interviews you about the unknowns, then writes `spec.md` with requirements and acceptance criteria |
| 2. Approach | `brainstorming-solutions` | you + agent | Two to four distinct approaches compared; you pick or combine one |
| 3. Verification | `defining-verification` | you + agent | How the agent proves each acceptance criterion in the running app, plus a reusable `verification-profile.md` for the project |
| 4. Launch | `planning-implementation` | you approve | `roadmap.md`: plans, phases, one PR per slice, which PRs need a human, and the autonomy contract (what the agent may push and merge) |
| 5. Implement | `implementing-plans` | agent | A branch and small commits for each PR slice |
| 6. Verify | `verifying-implementation` | agent | The app started and driven by browser, API or CLI; observed evidence for every acceptance criterion |
| 7. Quick review | `reviewing-code-changes` | agent | A fresh-context check that the change does what the spec says, before the PR exists |
| 8. Open the PR | `shipping-pull-requests` | agent | A PR with the verification report, marked `review:human` or `review:agent` |
| 9. Full review | `reviewing-code-changes` | agent | Up to five parallel reviewers, chosen by what the diff touches: architecture, security, conventions and idioms, efficiency, intent |
| 10. Land | `shipping-pull-requests` | agent or you | Agent PRs merge once approved, green on the reviewed head, and authorized; human PRs wait for you while the agent continues with independent work |

Not every work item needs every stage:

| Track | Stages |
|---|---|
| Quick fix | Implement, verify, PR with a review sized to the diff |
| Bugfix | A short spec from the repro, a failing check first, then the loop |
| Small change | The four starting stages in one message, one plan inline in the spec |
| Feature | All stages, one loop per PR slice |
| New app | `product-design` first if the product or UX is still open, then all stages with a walking skeleton as plan 1 |
| Refactor | Invariants in the spec, characterization checks before the first edit, small mechanical PRs |
| Spike | A timeboxed branch that is never merged; its findings feed the approach |

A bet from `product-context` enters the loop as a feature, or as a new app when there is no code yet. The loop reads the bet's context repository at its pinned commit and never writes there, takes the bet's requirements and acceptance criteria word for word, keeps the plans within the bet's appetite, and stops for you when the work outgrows it, would cross a no-go, or would change a contract the bet relies on. The finish report ends with a hand-back that the context repository folds in.

By default, the agent leaves these to your review: changes to authentication or authorization, crypto, secrets, payments or personal data; schemas, migrations and backfills; breaking public APIs; new or major-bumped dependencies; CI, infrastructure and build configuration; instruction files such as AGENTS.md; and user-visible UI, which you can release to the agent when you approve the roadmap. Deleted or weakened tests, unobserved acceptance criteria, and reviews that ran without a fresh context always go to you. Your project's pull request policy can change the defaults. The agent merges only with your recorded permission, only the exact commit it reviewed, never bypasses branch protection, never approves its own PR on the host, and asks before a merge that would deploy. Browser checks use whatever the agent can drive: Playwright MCP, Chrome DevTools MCP, Claude in Chrome, the Playwright test runner, or plain HTTP and CLI calls. A check that cannot run is reported as blocked, never as passed, and stops that slice until you decide how to verify it.

Install with `claude plugin install product-engineering@theultimate-dev` after marketplace setup, or `npx skills add theultimate-dev/skills/skills/product-engineering`. Start with the coordinator, or call any stage on its own:

```text
Use running-implementation-loops for this feature: saved searches with
email alerts. Interview me first, then take it all the way to PRs.

Use specifying-work-items to interview me about this bug report and
write the spec.

Use reviewing-code-changes to run the full five-lens review on PR 42.

Use shipping-pull-requests to open this branch as a PR and merge it if
it qualifies for agent review.

Use running-implementation-loops on bet roadmap/v1/bets/04-pantry-items.md
in ../larder-context at 1f3c9a2 as work item 04-pantry-items.
```

The [evaluation guide](evaluations/product-engineering/README.md) describes the behavioral trials and what they have shown so far. Track classification and full-review recall have been trialed; merge safety, stacked PRs and most other scenarios have not yet run on a real host, so treat the merge rules above as what the skills instruct, not yet as observed behavior.

## From a rough prompt to an engineered one

Hand `improving-prompts` the prompt you were about to send, in any language, for any model or harness. It works out where the prompt will run, diagnoses what is missing or in the way, and applies only the prompt and context engineering techniques that close those gaps. Missing facts become marked placeholders rather than invented details, and the skill never stops to ask questions, so it also works in non-interactive runs.

The reply is a short report and the prompt itself: the techniques applied and why, the techniques considered and rejected and why, the placeholders to fill, settings that belong outside the prompt text, and the enhanced prompt inside an `enhanced_prompt` tag, ready to copy. Name the target model to get the dated model-family adjustments; leave it out to get a neutral prompt.

Install with `claude plugin install prompt-engineering@theultimate-dev` after marketplace setup, or `npx skills add theultimate-dev/skills/skills/prompt-engineering`.

```text
Use improving-prompts on this prompt: "write a blog post about our new
export feature"

Use improving-prompts on the task below. It will run unattended in a
coding agent with the test suite available.

Use improving-prompts to turn this draft into a system prompt for a
support assistant that reads customer emails. Target Claude Opus 5.
```

## From a finished session to a sharper harness

Run `marginal-gains` at the end of a session with your agent. It reads what actually happened: your corrections, instructions you had to repeat, failures and retries, questions the repository could have answered, steps you did by hand, and what went well. It returns two or three suggestions for your harness, the most crucial first: an instruction file, a skill, memory, a hook or permission, a repository check, or the way you prompt. Each one quotes its evidence, gives the exact change, small enough to apply in minutes, and says what the next session should show if it worked. Nothing is applied until you pick it, and nothing is committed.

It keeps a ledger in a file you choose, outside your repositories. Each run checks the changes you applied against the new session, brings back the ones that slipped with a firmer fix, leaves out what you declined, and ranks friction higher each time it recurs. Your goals, written at the top of the ledger, decide which improvements matter most.

Install with `claude plugin install harness-engineering@theultimate-dev` after marketplace setup, or `npx skills add theultimate-dev/skills/skills/harness-engineering`. The [plugin's own page](skills/harness-engineering/README.md) shows how it works from one session to the next.

```text
Use marginal-gains before we wrap up.

Use marginal-gains on this session. My goals, in order: help my readers
and clients, grow my open-source projects, grow the company.

Use marginal-gains and also read my last five sessions in this project.
```

## From a full Docker disk to free space

Ask for `reclaiming-docker-disk-space` when a build fails with no space left on device, or the Docker disk is nearly full. It removes the data nothing uses any more and that is older than an age you pick, 24 hours by default: stopped containers, unused networks, unused images, build cache and anonymous volumes. Anything a container uses is kept, however old.

The cleanup is one bundled shell script, so it runs the same way every time. A dry run comes first and shows where the space is and every volume that would go. Named volumes are never removed: the unused ones are listed, and you say which may go. On Colima the disk is trimmed afterwards, so macOS gets the space back.

Install with `claude plugin install dev-environment@theultimate-dev` after marketplace setup, or `npx skills add theultimate-dev/skills/skills/dev-environment`. The script needs bash and the `docker` CLI.

```text
Use reclaiming-docker-disk-space. My Docker disk is 98% full.

Use reclaiming-docker-disk-space and remove everything older than 7 days.

Use reclaiming-docker-disk-space, dry run only. I want to see what would go.
```

## From product documents to bets ready to build

`product-context` keeps a long-running product's whole context in a Markdown repository of its own, next to the code: why and what the product is, how it is structured, why it is this way, and when and in what order it gets built. Agents building the product read it at a pinned commit and never write there. After each piece of work merges, the result is folded back in, so the documents stay true across versions.

| Layer | Holds | Kept by |
|---|---|---|
| `product/` | Overview, glossary, actors and use cases, requirements with permanent IDs | `curating-product-requirements` |
| `architecture/` | C4 views, runtime scenarios, data, deployment, cross-cutting rules, and the contracts several bets share, each tagged planned or built per version | `designing-system-architecture` |
| `decisions/` | Product and architecture decision records | `decision-records` from `foundations` |
| `roadmap/` | Versions and the gates between them, milestones, bets, risks and open questions | `planning-product-roadmaps`, `shaping-bets` |

Work moves in bets: units sized for an agent, closer to epics than to tasks. The word comes from Shape Up. A bet is shaped before anyone builds it, its appetite (one plan, or two to three) is fixed before anyone estimates, it is handed over whole, and a circuit breaker stops it rather than letting it grow. Each bet has an outcome you can demo, the requirement IDs it covers, observable acceptance criteria, no-gos, rabbit holes, scope that may be cut, and an ordered list of what to read.

| Step | Skill | What comes out |
|---|---|---|
| Set up or adopt | `structuring-product-context` | The repository, its `AGENTS.md` map and house rules; your existing documents moved in by a map you approve |
| Requirements | `curating-product-requirements` | The catalogue, kept free of duplicates as briefs, handoffs and feedback arrive |
| Architecture | `designing-system-architecture` | A baseline before the first bet, contracts before any bet consumes them, a refresh at each version |
| Roadmap | `planning-product-roadmaps` | Version briefs, milestones with exit criteria, the registers, and what's next |
| Bets | `shaping-bets` | Bets that cover each milestone exactly once, a readiness check, and the line that starts the `product-engineering` loop at a pinned commit |
| Close | `reconciling-product-context` | The bet's outcome folded back into requirements, architecture, contracts and indexes; drift audits on request |

`product-engineering` builds each bet in the code repository. It imports the bet's requirements and acceptance criteria word for word, interviews you only about what the bet leaves open, keeps the plans within the appetite, stops for you when the work outgrows it, and ends with a hand-back that `reconciling-product-context` folds in. `product-design` stays the place to work out one initiative's UX before its bets are shaped.

Install with `claude plugin install product-context@theultimate-dev` after marketplace setup, or `npx skills add theultimate-dev/skills/skills/product-context`.

```text
Use structuring-product-context to adopt the three product documents in
this folder into a product context repository. Show me the map first.

Use designing-system-architecture to write the baseline before we shape
the first bets.

Use shaping-bets to shape milestone 1.0 and hand the first ready bet to
the code repository next door.

Use reconciling-product-context: bet 04 is merged.
```

## From an idea to kept or removed

`product-prototyping` is for a prototype: a product with no planned versions, where you try an idea, test it, and keep it or remove it. It keeps the discipline of `product-context` in far fewer steps (requirements with permanent IDs, decisions with reasons, bets with observable checks) and drops versions, milestones, the roadmap and the pull-request loop. The context sits in a `context/` folder beside the code, and each app's history lives in its Keep a Changelog file.

| Step | Skill | What comes out | Your gate |
|---|---|---|---|
| Set up or adopt | `structuring-prototype-context` | `context/` in the prototype profile with its `AGENTS.md` map; your existing docs moved in by a map you approve | The map |
| Frame | `framing-prototype-ideas` | A one-page note: the problem, the evidence, two or three options, a recommendation, and a verdict to shape, park or stop | |
| Shape | `shaping-prototype-bets` | One bet of half a day to two days: an outcome, the requirement changes, checks that each say how they are proved, no-gos, and a keep-or-remove signal | Approve the bet and what the agent may do alone |
| Build | `building-prototype-bets` | The code, proved check by check and reviewed against the bet's intent by a fresh reviewer, a changelog entry, and the steps to try it | |
| Close | `closing-prototype-bets` | Kept: requirements and architecture marked built. Removed: the code reverted and the requirements dropped with the reason | Keep or remove |

A decision record names the trigger that moves the context to `product-context`, such as a planned release or a second contributor; `structuring-product-context` then restructures it.

Install with `claude plugin install product-prototyping@theultimate-dev` after marketplace setup, or `npx skills add theultimate-dev/skills/skills/product-prototyping`. The [plugin's own page](skills/product-prototyping/README.md) shows how a bet moves between its two gates and when to use `product-context` instead.

```text
Use structuring-prototype-context to set up context for this prototype.

Use framing-prototype-ideas: should we try a weekly recap email?

Use shaping-prototype-bets to turn that framing into a bet.

Use building-prototype-bets: bet 03 is approved.

Use closing-prototype-bets: I tried bet 03, keep it.
```

## From an undrawn system to an architecture everyone can read

`software-architecture` is for the architecture of an application that is meant to last, in whatever repository it lives: your own app, or a client's you have just been handed. The architecture is kept as Markdown files with Mermaid diagrams, one question per view, with every element tied to the file that proves it. Those files are the source of truth and read fine on GitHub. People look at them through one built page, `architecture.html`, with pan, zoom, light and dark, and any two views side by side, so nobody installs a tool to read your architecture. Each skill works with no other plugin installed.

| Step | Skill | What comes out | Your gate |
|---|---|---|---|
| Recover | `recovering-built-architecture` | Context and container views of what is really built, each element and relationship with evidence, and a list of blind spots with what would settle each | |
| Evaluate | `evaluating-architecture-risks` | A dated risk review: three to five measurable scenarios traced through the views, risks ranked and pinned to elements, trade-offs, and the next check for each top risk | |
| Explore | `exploring-architecture-options` | An options study: two or three options that differ in kind, each as a view, a matrix with a sentence per cell, a recommendation and what would reverse it | Pick an option |
| Simplify | `simplifying-system-architecture` | A simplification study: before and after views, a row per scenario showing it still holds, what each removed part guaranteed and where that guarantee now lives; or "nothing should change", with reasons | Accept, narrow or decline |
| Draw | `drawing-architecture-views` | One view for one question, a guide to the existing views for a named audience, and the rebuilt `architecture.html` | |

A study is an analysis to check, not a result: each one gets a second pass that tries to break it before you see it, by a separate agent where the harness can start one, and records what that pass found, and its verdicts rest on evidence cells and trace ledgers you can open. On an existing application the usual order is recover, evaluate, then simplify or explore, then a decision record and the updated views. On a new system, start with explore. Each skill also works alone and names the one that fits next. Views and studies go where your `AGENTS.md` points, or to `context/architecture/` when it points nowhere, and you commit them yourself. Inside a product context repository, `designing-system-architecture` in `product-context` owns the architecture, and these skills hand it their studies.

Install with `claude plugin install software-architecture@theultimate-dev` after marketplace setup, or `npx skills add theultimate-dev/skills/skills/software-architecture`. Rebuilding the page uses a bundled bash script where a shell is available; the built page loads Mermaid from one pinned address, and its Save button makes a copy that opens with no network.

```text
Use recovering-built-architecture: what is really there in this repository?

Use evaluating-architecture-risks to take a critical look at how sync works before we add a second mobile app.

Use exploring-architecture-options: we want lists to update live on every device. What are our options?

Use simplifying-system-architecture: this feels heavy for a small app. Can we drop the queue?

Use drawing-architecture-views to explain the architecture to the new mobile developer.
```

## Install

Two routes. Use one per machine; installing the same skill through both gives you two copies.

- **Route A, plugin marketplace.** You work in Claude Code or Copilot CLI and want categories as named, versioned plugins that update in place.
- **Route B, `npx skills`.** Any other harness, or you want one skill without the rest.

### Route A: plugin marketplace

Claude Code:

```bash
claude plugin marketplace add theultimate-dev/skills
claude plugin install foundations@theultimate-dev
```

Add `--scope project` to share a plugin with everyone working in the current repository.

Copilot CLI reads the same manifest:

```bash
copilot plugin marketplace add theultimate-dev/skills
copilot plugin install foundations@theultimate-dev
```

You get skills namespaced by category, for example `/foundations:decision-records`.

### Route B: `npx skills`

The [skills CLI](https://github.com/vercel-labs/skills) installs into dozens of agents, Claude Code, Codex, Copilot, Grok Build, Pi and Cursor among them. It asks which agents to target and can symlink one copy into all of them.

```bash
# a whole category (the repository folder is skills/, hence skills/skills)
npx skills add theultimate-dev/skills/skills/foundations

# every agent on this machine, user scope, no prompts
npx skills add theultimate-dev/skills/skills/foundations -g -a '*' -y

# one skill
npx skills add theultimate-dev/skills --skill decision-records
```

You get flat skills invoked by name, `/decision-records` or `$decision-records` depending on the harness.

## Update

The two routes update on different signals.

Route A updates a plugin when that plugin is released. Each release bumps the plugin's version in the marketplace manifest, and Claude Code and Copilot CLI fetch a new copy only when that version changes. A fresh install copies whatever is on `main` at that moment.

```bash
claude plugin marketplace update theultimate-dev
claude plugin update foundations@theultimate-dev
```

Or turn it on once: `/plugin` → Marketplaces → `theultimate-dev` → Enable auto-update. Third-party marketplaces are off by default. With it on, Claude Code updates in the background after startup and prompts you to `/reload-plugins`.

Copilot CLI: `copilot plugin marketplace update theultimate-dev && copilot plugin update foundations@theultimate-dev`.

Route B follows `main`, not releases. `npx skills update` reinstalls every skill whose folder changed on `main` since you installed it, released or not. To get released versions only, pin a release tag, as described below.

```bash
npx skills update                      # everything this CLI installed
npx skills update decision-records -g  # one skill, user scope
```

## Pin a release

Each plugin's releases are tagged `<category>--vX.Y.Z`, for example `foundations--v0.1.0`. The marketplace's own releases are tagged `vX.Y.Z`. The [releases page](https://github.com/theultimate-dev/skills/releases) lists them all with their notes.

Route A: add the marketplace at a tag. This pins the whole catalog, every plugin included, at that tag's commit, including any plugin changes merged but not yet released at that commit. To move to a newer tag, remove the marketplace (this uninstalls its plugins) and add it again.

```bash
claude plugin marketplace add https://github.com/theultimate-dev/skills.git#v0.1.0
```

Route B: pin each category at its own tag. A pinned install stays at its tag until you run `add` again with a newer one.

```bash
npx skills add theultimate-dev/skills/skills/foundations#foundations--v0.1.0
```

## Remove

```bash
claude plugin uninstall foundations@theultimate-dev   # route A
claude plugin marketplace remove theultimate-dev      # route A; also uninstalls its plugins
npx skills remove decision-records                    # route B; `npx skills list` shows what is installed
```

## Other harnesses and GUI clients

Documented by the tools, not yet run by me. Open an issue if one misbehaves.

| Client | Install | Update |
|---|---|---|
| Pi | `pi install git:github.com/theultimate-dev/skills` (all categories; Pi reads nested folders) | `pi update git:github.com/theultimate-dev/skills` |
| APM | `apm install theultimate-dev/skills/skills/foundations` | `apm update` |
| Claude.ai, Claude Desktop, Cowork, ChatGPT | On the [releases page](https://github.com/theultimate-dev/skills/releases), open the newest `<category>--vX.Y.Z` release, download `<skill>-<version>.zip`, and upload it in the client's skills settings | Upload the zip from the category's next release |

## Versioning

Each category is a plugin with its own [SemVer](https://semver.org/spec/v2.0.0.html) version, changelog (`skills/<category>/CHANGELOG.md`), and releases, tagged `<category>--vX.Y.Z` on `main`. A plugin release carries that plugin's notes and one zip per skill. A new skill is a minor release of its plugin. Renaming or removing a skill is a breaking change, and until a plugin reaches 1.0.0 a breaking change bumps its minor version.

The marketplace is versioned too. [CHANGELOG.md](CHANGELOG.md) and `vX.Y.Z` tags cover plugins added, renamed, or removed, install routes, and release assets. Every plugin release is also a marketplace release, at least a patch, whose notes list each plugin released with a link to its release, so the Latest release on the [releases page](https://github.com/theultimate-dev/skills/releases) always names the newest plugin versions. The decisions behind this shape are in [decisions/](decisions/README.md).

## License

[MIT](LICENSE).
