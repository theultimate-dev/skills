# Context audit: [YYYY-MM-DD] at `[short sha]`

<!-- Fill every [bracket]. Rank Needs a decision by severity: blocking, should fix, note. Name every check that could not run under Not checked. Fill Deferred once the user has decided. Deliver the report in the conversation; it is not committed. Delete this comment. -->

Scope: [whole repository | paths] · Checks run: [N] of 11 · Findings: [N] blocking · [N] should fix · [N] notes · Fixed in place: [N]

## Needs a decision

| # | Severity | Check | Where | Evidence | Proposed fix |
|---|---|---|---|---|---|
| 1 | [blocking] | [Requirement ownership] | [`roadmap/v1/bets/08-week-of-meals.md`, `roadmap/v1/bets/09-meal-plan-sync.md`] | [Both cover MEA-02 in full] | [Bet 09 covers MEA-02 part: sync only; Bet 08 keeps the rest] |

## Fixed in place

| # | Check | Where | Fix |
|---|---|---|---|
| 1 | [Derived indexes] | [`roadmap/v1/bets/README.md`] | [Bet 07 status: in delivery → done, from the bet file] |

## Deferred

| # | Finding | Home |
|---|---|---|
| 1 | [Needs a decision #N, the user's reason] | [`roadmap/open-questions.md` OQ-NN, `roadmap/risks.md` RSK-NN, issue #NN, the place `AGENTS.md` names, or none: the next audit raises it again] |

## Clean

- [Checks that found nothing, by number and name]

## Not checked

- [Check and reason: "8 Quiet bets: no access to the code host"]
