# Audit map: <repository> at <short SHA>, <YYYY-MM-DD>

The rule: a file stays in git only while a person or an agent needs it in a later session. Nothing below has been changed yet. Approve the map, or change any row, and the changes run in the order at the end. Nothing is committed without your yes.

Shown here first, without writing anything to the repository. Once approved, and once the working folder is set up, it is saved at `<folder>/audit/<YYYY-MM-DD>-audit-map.md`. The rows are the candidates only.

## Summary

| Verdict | Files | Bytes |
|---|---|---|
| Keep | <n> | <bytes> |
| Extract, then keep in the working folder | <n> | <bytes> |
| Remove | <n> | <bytes> |
| Undecided | <n> | <bytes> |

## Files

| # | Files | Verdict | Destination in the working folder | Read later by, for what | Referred to by | Durable content and its home |
|---|---|---|---|---|---|---|
| 1 | `<path>` | keep / extract, then keep in the working folder / remove / undecided | `<folder>/<task>/<file name>`, or — | <who, for what> or nobody | `<file>:<line>`, or nothing | <quote or summary> → `<home>`, or — |

Every destination is unique in this map, absent from the store, and its folder resolves on disk inside the store; checked on <YYYY-MM-DD>.

## Durable content to extract first

| # | From | Content | Home |
|---|---|---|---|
| 1 | `<file>` | <the sentence or fact, quoted or summarised> | <decision record / `docs/<file>` / instruction file / issue> |

## References to fix

| In | Points at | Change |
|---|---|---|
| `<file>:<line>` | `<path leaving git>` | <new target, or remove the link> |

## Open questions

- Row <n>: <the question that decides an undecided row; it changes nothing until answered>

## Order of changes after approval

1. Extract the durable content above into its homes.
2. Fix the references above.
3. Move each file marked "keep in the working folder" to its destination, one at a time, as the audit reference shows: check the source is a regular file, not a symbolic link, which waits for the person; check the destination is absent and its folder is inside the store, record the file's checksum, `mv -n`, confirm the checksum at the destination, then `git rm --cached -- <path>`. Stop at the first file that fails, recover as the reference says, and ask.
4. Remove the files marked "remove" with `git rm -r -- <path>`.
5. Stage the extraction and the reference fixes with `git add -- <file>`.
6. Check: `git status --short` shows only these changes, all staged; `git grep -n -F -e` for each removed name finds nothing; the repository's own checks pass.
7. Commit with your yes, with a message that says where the durable content went.
