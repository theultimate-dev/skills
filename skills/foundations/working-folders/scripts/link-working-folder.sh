#!/usr/bin/env bash
# link-working-folder.sh: give this checkout of a git repository its link to the
# working folder's store, so every worktree and the main checkout see the same
# ignored files, and removing a worktree removes only its link.
#
# The store is one real folder outside every linked worktree. By default it is
# the main checkout's own folder, <main checkout>/specifications. Each checkout
# that does not hold the store gets a symbolic link at the same relative path,
# with an absolute target. A store elsewhere, given once with --store, is
# recorded with `git config --local`, which every worktree of the clone reads.
#
# It links an empty checkout on its own. Anything that moves files or replaces
# a link waits for an explicit flag: --move-files or --relink. It never deletes
# or overwrites a file, and it stops before any change when a path collides,
# git tracks files in the folder, or a link inside the folder would change.
#
# Needs: bash 3.2 or newer, git 2.36 or newer, and the usual tools (find, mv,
# ln, mkdir, rmdir, readlink).

set -u

DEFAULT_NAME="specifications"
DRY_RUN=0
RELINK=0
MOVE_FILES=0
ARG_NAME=""
ARG_STORE=""
ARG_NAME_SET=0
ARG_STORE_SET=0

usage() {
  cat <<'EOF'
Usage: link-working-folder.sh [--dry-run] [--name <folder>] [--store <path>]
                              [--move-files] [--relink]

Run it from anywhere inside a checkout of the repository: the main checkout or
a linked worktree. It links that checkout's working folder to the store.

  --dry-run         Change nothing. Print what a real run would do.
  --name <folder>   The working folder's name at the checkout's root.
                    Default: the recorded name, else "specifications".
                    Letters, digits, ".", "_", "-" and inner spaces; it starts
                    with a letter, a digit, "." or "_", and is not ".git".
  --store <path>    Where the folder's files live, outside every linked
                    worktree and outside the git directory. Default: the
                    recorded store, else the main checkout's own folder. A
                    relative path is taken from the current directory. Its
                    parent folder must exist. Inside the repository, only the
                    main checkout's own folder of that name can be the store.
                    A submodule, or a clone whose git directory is kept apart
                    from it, has no default: pass a folder outside the
                    repository, and for a submodule outside the superproject.
  --move-files      Allow moving the files of a real folder at the link's
                    place into the store. Without it, the run shows the moves
                    and stops.
  --relink          Allow replacing a link that points anywhere but the store,
                    including a broken one. The files it pointed to stay put.
  -h, --help        Show this help.

A name or store other than the default is recorded in the clone's local git
config (working-folder.name, working-folder.store), so later runs in any
worktree of the clone need no arguments. A fresh clone has no record: pass
the same --name and --store there.

Names and paths containing a newline are not supported.

Exit codes:
  0  done, or nothing to do
  1  wrong arguments, an unusable name or store, or git failed. Nothing was
     changed, unless creating the store or the link failed after a
     non-default name or store was recorded; a rerun reuses that record
  2  done, but the ignore pattern needs attention (the message says which fix)
  3  stopped before changing anything: a person has to decide
  4  stopped partway through moving files; the message says what is where and
     prints the command that finishes the job
EOF
}

say() { printf '%s\n' "$*"; }
act() { if [ "$DRY_RUN" -eq 1 ]; then say "would: $*"; else say "do: $*"; fi; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
stop() { printf 'stopped: %s\n' "$*" >&2; exit 3; }
partway() { printf 'stopped partway: %s\nTo finish: %s\n' "$*" "$RERUN" >&2; exit 4; }
interrupted() {
  if [ "$MOVING" -eq 1 ]; then
    printf 'interrupted while moving files. %s.\nTo finish: %s\n' "$WHERE" "$RERUN" >&2
  fi
  exit "$1"
}
MOVING=0
RERUN=""
WHERE=""

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --relink) RELINK=1; shift ;;
    --move-files) MOVE_FILES=1; shift ;;
    --name)
      [ $# -ge 2 ] || die "--name needs a value"
      ARG_NAME="$2"; ARG_NAME_SET=1; shift 2 ;;
    --name=*) ARG_NAME="${1#*=}"; ARG_NAME_SET=1; shift ;;
    --store)
      [ $# -ge 2 ] || die "--store needs a value"
      ARG_STORE="$2"; ARG_STORE_SET=1; shift 2 ;;
    --store=*) ARG_STORE="${1#*=}"; ARG_STORE_SET=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'error: unknown argument: %s\n' "$1" >&2; usage >&2; exit 1 ;;
  esac
done

NL=$'\n'
TAB=$'\t'
command -v git >/dev/null 2>&1 || die "git is not on PATH"

TMP=$(mktemp -d "${TMPDIR:-/tmp}/link-working-folder.XXXXXX") || die "could not create a temporary folder"
LOCK=""
cleanup() {
  if [ -n "$LOCK" ]; then rm -f "$LOCK/pid"; rmdir "$LOCK" 2>/dev/null; fi
  rm -rf "$TMP"
}
trap cleanup EXIT
trap 'interrupted 129' HUP
trap 'interrupted 130' INT
trap 'interrupted 143' TERM

# Physical path of an existing folder, with links and ".." resolved on disk;
# empty when it is not one.
physical() { ( cd -P -- "$1" 2>/dev/null && pwd -P ); }

# Lexical normal form of an absolute path: no ".", "..", or doubled slashes.
normalize() {
  local IFS=/ part n
  local -a stack
  stack=()
  set -f
  for part in $1; do
    case "$part" in
      ""|.) ;;
      ..) n=${#stack[@]}; [ "$n" -gt 0 ] && unset "stack[$((n - 1))]" ;;
      *) stack[${#stack[@]}]="$part" ;;
    esac
  done
  set +f
  if [ ${#stack[@]} -eq 0 ]; then printf '/'; else printf '/%s' "${stack[@]}"; fi
}

# Is $1 equal to $2 or inside it? Both normalized absolute paths, by spelling.
inside() { case "$1/" in "$2"/*) return 0 ;; esac; return 1; }

# within PATH ROOT: is PATH, or one of its existing ancestors, the same folder
# as ROOT? Compares file-system identity (-ef), so a case alias on a file
# system that ignores case, or a path through a link, is still caught.
within() {
  local p="$1"
  while [ -n "$p" ]; do
    if [ -e "$p" ] && [ "$p" -ef "$2" ]; then return 0; fi
    [ "$p" = / ] && return 1
    p=$(dirname -- "$p")
  done
  return 1
}
# same_path A B: the same spelling, or the same existing folder.
same_path() { [ "$1" = "$2" ] || { [ -e "$1" ] && [ "$1" -ef "$2" ]; }; }

# --- The checkout, the git directory, the worktrees ----------------------------------

TOP=$(git rev-parse --show-toplevel 2>"$TMP/err") || die "run this inside a checkout of the repository (the main checkout or a linked worktree). git said: $(cat "$TMP/err")"
[ -n "$TOP" ] || die "run this inside a checkout of the repository, not in a bare repository"
TOP_P=$(physical "$TOP")
[ -n "$TOP_P" ] || die "cannot resolve the checkout's path: $TOP"
# A submodule: its git directory lives in the superproject's, so the first
# worktree record is not a checkout, and a folder beside it is in the
# superproject's working tree.
SUPER=$(git -C "$TOP" rev-parse --show-superproject-working-tree 2>"$TMP/err") || die "git rev-parse --show-superproject-working-tree failed: $(cat "$TMP/err")"
SUPER_P=""
[ -n "$SUPER" ] && SUPER_P=$(physical "$SUPER")
COMMON=$(git -C "$TOP" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || die "git rev-parse --git-common-dir failed (git 2.36 or newer is needed)"
COMMON_P=$(physical "$COMMON")
[ -n "$COMMON_P" ] || die "cannot resolve the git directory: $COMMON"

# --- Lock: one run at a time across the clone's checkouts -----------------------------
# Taken before the recorded name and store are read, so two runs cannot each
# choose a store from the same stale reading.

if [ "$DRY_RUN" -eq 0 ]; then
  if mkdir "$COMMON_P/working-folder.lock" 2>/dev/null; then
    LOCK="$COMMON_P/working-folder.lock"
    printf '%s\n' "$$" > "$LOCK/pid"
  else
    holder=$(cat "$COMMON_P/working-folder.lock/pid" 2>/dev/null || echo unknown)
    stop "another run of this script holds the lock $COMMON_P/working-folder.lock (process $holder). Wait for it to finish. If no run is active, remove the lock with: rm -r '$COMMON_P/working-folder.lock'"
  fi
elif [ -d "$COMMON_P/working-folder.lock" ]; then
  say "note: another run holds the lock $COMMON_P/working-folder.lock; a real run now would stop"
fi


# The main checkout is the first record of `git worktree list --porcelain -z`;
# a bare repository has none. Records are NUL-separated, so any path works.
git -C "$TOP" worktree list --porcelain -z > "$TMP/worktrees" 2>"$TMP/err" \
  || die "git worktree list --porcelain -z failed (git 2.36 or newer is needed): $(cat "$TMP/err")"
MAIN=""
BARE=0
record_no=0
LINKED_P="$TMP/linked"   # physical paths of linked worktrees, NUL-separated
: > "$LINKED_P"
while IFS= read -r -d '' field; do
  case "$field" in
    "") record_no=$((record_no + 1)) ;;
    "worktree "*)
      path="${field#worktree }"
      if [ "$record_no" -eq 0 ]; then MAIN="$path"
      else
        p=$(physical "$path")
        [ -n "$p" ] && printf '%s\0' "$p" >> "$LINKED_P"
      fi ;;
    bare) [ "$record_no" -eq 0 ] && BARE=1 ;;
  esac
done < "$TMP/worktrees"
[ "$BARE" -eq 1 ] && MAIN=""
MAIN_P=""
if [ -n "$MAIN" ]; then
  MAIN_P=$(physical "$MAIN")
  [ -n "$MAIN_P" ] || die "the main checkout $MAIN does not exist; run git worktree repair or prune first"
fi
# A git directory kept apart from its checkout (a submodule, or a clone made
# with --separate-git-dir): the first record names the git directory, not a
# checkout, so the main checkout is unknown.
SEPARATE=0
if [ -n "$MAIN_P" ] && [ "$MAIN_P" -ef "$COMMON_P" ]; then
  SEPARATE=1; MAIN=""; MAIN_P=""
fi
inside_linked_worktree() {
  local wt
  while IFS= read -r -d '' wt; do
    if within "$1" "$wt"; then printf '%s' "$wt"; return 0; fi
  done < "$LINKED_P"
  return 1
}

# --- Config: read the exact bytes, tell a missing key from a failure --------------------

read_config() {
  # read_config KEY: sets CONFIG_VALUE to the exact bytes and returns 0; returns
  # 1 when the key is unset; stops the run when git fails. Called directly, never
  # in a command substitution, so that a stop stops the script.
  local rc
  CONFIG_VALUE=""
  git -C "$TOP" config --local -z --get "$1" > "$TMP/config" 2>"$TMP/err"
  rc=$?
  [ "$rc" -eq 1 ] && return 1
  [ "$rc" -eq 0 ] || die "git config --get $1 failed: $(cat "$TMP/err")"
  IFS= read -r -d '' CONFIG_VALUE < "$TMP/config"
  return 0
}

valid_name() {
  case "$1" in
    ""|.|..|*"$NL"*|*/*|*\\*) return 1 ;;
  esac
  case "$1" in [A-Za-z0-9._]*) ;; *) return 1 ;; esac
  case "$1" in *[!A-Za-z0-9._\ -]*) return 1 ;; esac
  case "$1" in *" ") return 1 ;; esac
  local lower
  lower=$(printf '%s' "$1" | tr 'A-Z' 'a-z')
  [ "$lower" != ".git" ]
}
NAME_RULE="letters, digits, '.', '_', '-' and inner spaces, starting with a letter, a digit, '.' or '_', and not .git"

# --- Folder name ---------------------------------------------------------------------

REC_NAME=""
HAVE_REC_NAME=0
if read_config working-folder.name; then HAVE_REC_NAME=1; REC_NAME="$CONFIG_VALUE"; fi
if [ "$HAVE_REC_NAME" -eq 1 ] && ! valid_name "$REC_NAME"; then
  die "the recorded folder name is not one this script handles ($NAME_RULE). Fix it with: git config --local working-folder.name <name>"
fi
if [ "$ARG_NAME_SET" -eq 1 ]; then
  valid_name "$ARG_NAME" || die "--name takes one folder name at the checkout's root: $NAME_RULE"
  if [ "$HAVE_REC_NAME" -eq 1 ] && [ "$ARG_NAME" != "$REC_NAME" ]; then
    die "this clone records the folder name '$REC_NAME'. To change it, move the folder in every checkout, then run: git config --local working-folder.name <new name>"
  fi
  NAME="$ARG_NAME"
elif [ "$HAVE_REC_NAME" -eq 1 ]; then
  NAME="$REC_NAME"
else
  NAME="$DEFAULT_NAME"
fi

# --- Store ---------------------------------------------------------------------------

REC_STORE=""
HAVE_REC_STORE=0
if read_config working-folder.store; then HAVE_REC_STORE=1; REC_STORE="$CONFIG_VALUE"; fi

absolute() {
  case "$1" in /*) printf '%s' "$1" ;; *) printf '%s/%s' "$PWD" "$1" ;; esac
}
check_store_text() {
  case "$1" in
    "") die "$2 is empty" ;;
    *"$NL"*) die "$2 contains a newline, which this script does not handle. Choose a path without one" ;;
  esac
}

if [ "$ARG_STORE_SET" -eq 1 ]; then
  check_store_text "$ARG_STORE" "--store"
  STORE=$(absolute "$ARG_STORE")
elif [ "$HAVE_REC_STORE" -eq 1 ]; then
  check_store_text "$REC_STORE" "the recorded working-folder.store"
  case "$REC_STORE" in /*) ;; *) die "the recorded working-folder.store is not an absolute path: $REC_STORE" ;; esac
  STORE="$REC_STORE"
elif [ -n "$SUPER" ]; then
  die "this checkout is a submodule of $SUPER, so the store has no default. Choose a folder outside the superproject's checkout and pass it with --store"
elif [ "$SEPARATE" -eq 1 ]; then
  die "the git directory $COMMON is kept apart from the checkout, so the script cannot tell which checkout would hold the default store. Choose a folder outside the repository and pass it with --store"
elif [ -n "$MAIN" ]; then
  STORE="$MAIN_P/$NAME"
else
  die "this repository has no main checkout (a bare repository), so the store has no default. Choose a folder outside every worktree and outside the git directory, and pass it with --store, for example --store <folder beside the repository>/<repository>-$NAME"
fi
[ "$STORE" != "/" ] || die "the store cannot be /"

# Resolve the store's parent on disk, following links and ".." as the file
# system does, then add the last name.
store_leaf=$(basename -- "$STORE")
case "$store_leaf" in .|..|/) die "the store must end in a folder name: $STORE" ;; esac
STORE_PARENT_P=$(physical "$(dirname -- "$STORE")")
[ -n "$STORE_PARENT_P" ] || die "the store's parent folder does not exist: $(dirname -- "$STORE"). Create it first, or choose another --store"
STORE_P="${STORE_PARENT_P%/}/$store_leaf"
# The resolved path can differ from the typed one, through a link.
check_store_text "$STORE_P" "the store's resolved path, $STORE_P,"

if [ "$ARG_STORE_SET" -eq 1 ] && [ "$HAVE_REC_STORE" -eq 1 ]; then
  rec_parent=$(physical "$(dirname -- "$REC_STORE")")
  if ! same_path "${rec_parent%/}/$(basename -- "$REC_STORE")" "$STORE_P"; then
    die "this clone records the store '$REC_STORE'. To change it, move its files, run: git config --local working-folder.store <new path>, then run this script with --relink in every checkout"
  fi
fi

PLACE="$TOP/$NAME"
PLACE_P="$TOP_P/$NAME"
HERE_IS_STORE=0
if [ "$PLACE_P" = "$STORE_P" ] || { [ -d "$PLACE" ] && [ ! -L "$PLACE" ] && [ "$PLACE" -ef "$STORE_P" ]; }; then
  HERE_IS_STORE=1
  STORE_P="$PLACE_P"
fi
# Is the store the main checkout's own folder of this name, by any spelling?
is_main_folder() {
  [ -n "$MAIN_P" ] || return 1
  [ "$STORE_P" = "$MAIN_P/$NAME" ] && return 0
  [ -d "$MAIN_P/$NAME" ] && [ ! -L "$MAIN_P/$NAME" ] && [ "$STORE_P" -ef "$MAIN_P/$NAME" ]
}

# Validate the whole location before any write or any early success.
if [ -L "$STORE" ] || [ -L "$STORE_P" ]; then
  stop "the store $STORE is a symbolic link. Point --store at the real folder"
elif [ -e "$STORE" ] && [ ! -d "$STORE" ]; then
  stop "the store $STORE is a file, not a folder"
fi
if wt=$(inside_linked_worktree "$STORE_P"); then
  die "the store $STORE_P is inside the linked worktree $wt, which git worktree remove would delete with it. Choose a store in the main checkout or outside the repository"
fi
if within "$STORE_P" "$COMMON_P"; then
  die "the store $STORE_P is inside the git directory $COMMON. Choose a store outside it"
fi
if [ "$HERE_IS_STORE" -eq 0 ] && [ -d "$PLACE" ] && [ ! -L "$PLACE" ] && within "$STORE_P" "$PLACE_P"; then
  die "the store $STORE_P is inside the folder it would replace, $PLACE. Choose a store outside it"
fi
if [ "$HERE_IS_STORE" -eq 0 ] && within "$STORE_P" "$TOP_P"; then
  die "the store $STORE_P is inside this checkout, where git would see its files. Choose a folder outside it"
fi
if [ -n "$SUPER_P" ] && within "$STORE_P" "$SUPER_P"; then
  die "the store $STORE_P is inside the checkout of the superproject $SUPER, where git would see its files. Choose a folder outside it"
fi
if [ -n "$MAIN_P" ] && within "$STORE_P" "$MAIN_P" && ! is_main_folder; then
  die "the store $STORE_P is inside the main checkout, where git would see its files. Inside the repository only the main checkout's own $NAME folder can be the store; choose that, or a folder outside the repository"
fi

say "checkout:       $TOP"
if [ -n "$MAIN" ]; then say "main checkout:  $MAIN"
elif [ "$SEPARATE" -eq 1 ]; then say "main checkout:  unknown (separate git directory)"
else say "main checkout:  none (bare repository)"; fi
say "working folder: $NAME"
say "store:          $STORE_P"
[ "$DRY_RUN" -eq 1 ] && say "dry run: nothing is changed"
say ""

# --- Refuse when git tracks files in the folder ------------------------------------------

# git's own reading of the value, so TRUE, yes, on and 1 all count; unset is
# false, and any other failure stops the run.
IGNORECASE=false
git -C "$TOP" config --bool --get core.ignorecase > "$TMP/config" 2>"$TMP/err"
case $? in
  0) [ "$(cat "$TMP/config")" = true ] && IGNORECASE=true ;;
  1) ;;
  *) die "git config --bool core.ignorecase failed: $(cat "$TMP/err")" ;;
esac
if [ "$IGNORECASE" = true ]; then SPEC=":(literal,icase)$NAME"; else SPEC=":(literal)$NAME"; fi
tracked_in() {
  # tracked_in CHECKOUT: sets TRACKED to the first tracked paths; stops the run
  # when git fails. Called directly, never in a command substitution.
  git -C "$1" ls-files -z -- "$SPEC" > "$TMP/tracked" 2>"$TMP/err" \
    || die "git ls-files failed in $1: $(cat "$TMP/err")"
  TRACKED=$(tr '\0' '\n' < "$TMP/tracked" | head -5)
}
tracked_in "$TOP"
if [ -z "$TRACKED" ] && [ -n "$MAIN" ] && [ "$MAIN_P" != "$TOP_P" ] && is_main_folder; then
  tracked_in "$MAIN_P"
fi
tracked="$TRACKED"
if [ -n "$tracked" ]; then
  say "Tracked files under $NAME/, the first of them:"
  printf '%s\n' "$tracked" | sed 's/^/  /'
  stop "git tracks files in $NAME/. Settle them first: audit them, move what must stay to a file outside the folder, and untrack the rest with git rm -r --cached -- '$NAME'"
fi

# --- Plan what happens at the place -----------------------------------------------------

DANGLING=0
ACTION=""      # none | create-store | link | empty-folder | move | replace-link
STORE_MISSING=0
[ -d "$STORE" ] || STORE_MISSING=1
target=""

if [ "$HERE_IS_STORE" -eq 1 ]; then
  if [ -L "$PLACE" ]; then
    stop "$PLACE is a symbolic link, but it is where the store should be. Check the recorded store with: git config --local --get working-folder.store"
  fi
  if [ -d "$PLACE" ]; then
    say "ok: this checkout holds the store at $PLACE; nothing to link"
    ACTION=none
  else
    ACTION=create-store
  fi
elif [ -L "$PLACE" ]; then
  target=$(readlink -- "$PLACE")
  if [ -e "$PLACE" ]; then
    if [ -d "$PLACE" ] && [ -d "$STORE_P" ] && [ "$PLACE" -ef "$STORE_P" ]; then
      say "ok: $PLACE already links to the store"
      ACTION=none
    else
      say "$PLACE links to $target, not to the store $STORE."
      ACTION=replace-link
    fi
  else
    t="$target"; case "$t" in /*) ;; *) t="$TOP_P/$t" ;; esac
    if [ "$(normalize "$t")" = "$STORE_P" ] || [ "$target" = "$STORE" ]; then
      stop "$PLACE links to the store $STORE, but the store does not exist: it may have been moved or deleted. Restore it, or record where it went with git config --local working-folder.store <path>. To start an empty store there instead, run mkdir '$STORE' and run this script again"
    fi
    say "$PLACE links to $target, which does not exist: the repository, the store or the link's target may have moved."
    ACTION=replace-link
    DANGLING=1
  fi
elif [ -d "$PLACE" ]; then
  if [ -z "$(find "$PLACE" -mindepth 1 ! -type d -print 2>/dev/null | head -1)" ]; then
    say "$PLACE is a real folder holding no files."
    ACTION=empty-folder
  else
    ACTION=move
  fi
elif [ -e "$PLACE" ]; then
  stop "$PLACE is a file, not a folder or a link. Rename it, then run this script again"
else
  ACTION=link
fi

# --- The ignore status the place will have, read before anything changes ------------------

# check_ignore: sets RC, SRC and PATTERN from git check-ignore -v for the name.
check_ignore() {
  local out
  out=$(git -C "$TOP" check-ignore -v --no-index -- "$NAME" 2>"$TMP/err")
  RC=$?
  [ "$RC" -le 1 ] || die "git check-ignore failed: $(cat "$TMP/err")"
  SRC=""; PATTERN=""
  if [ "$RC" -eq 0 ]; then
    out="${out%%"$TAB"*}"
    PATTERN="${out##*:}"
    SRC="${out%:*}"
  fi
}
link_ignore_problem() {
  # Prints nothing when a link at the place will be ignored; otherwise the fix.
  # PATTERN comes from check_ignore. With a real folder at the place now, a
  # pattern ending in a slash matches it but would not match the link.
  local slash=0 branch
  case "$PATTERN" in
    "!"*) printf '%s' "$SRC un-ignores $NAME with the pattern $PATTERN. Remove or change that line on the default branch"; return ;;
    */) slash=1 ;;
    ?*) return ;;
  esac
  if [ "$slash" -eq 0 ] && [ -f "$TOP/.gitignore" ] && grep -Fx -e "$NAME/" -e "/$NAME/" "$TOP/.gitignore" >/dev/null 2>&1; then
    slash=1
  fi
  if [ -n "$MAIN" ] && [ "$MAIN_P" != "$TOP_P" ] && \
     git -C "$MAIN_P" show HEAD:.gitignore 2>/dev/null | grep -Fx -e "/$NAME" -e "$NAME" >/dev/null; then
    branch=$(git -C "$MAIN_P" symbolic-ref --short -q HEAD 2>/dev/null || echo "the main checkout's commit")
    printf '%s' "this branch predates the /$NAME line that $branch has in .gitignore. Merge or rebase this branch onto $branch, with the person's yes; editing the line on this branch as well would duplicate the change. Until then git status lists the link and git add -A would commit it"
    return
  fi
  if [ "$slash" -eq 1 ]; then
    printf '%s' ".gitignore ignores $NAME only with a trailing slash, which matches only real folders, so the link will not be ignored. Change the line to /$NAME on the default branch, commit it, and merge or rebase the other branches"
    return
  fi
  printf '%s' "git does not ignore $NAME in this checkout, so git status lists the link and git add -A would commit it. Add the line /$NAME to .gitignore on the default branch, commit it, and merge or rebase the other branches"
}

IGNORE_MSG=""
check_ignore
if [ "$HERE_IS_STORE" -eq 1 ]; then
  # The store is a real folder here. Warn too when the pattern would miss the links elsewhere.
  case "$PATTERN" in
    "") if [ -f "$TOP/.gitignore" ] && grep -Fx -e "$NAME/" -e "/$NAME/" "$TOP/.gitignore" >/dev/null 2>&1; then
          IGNORE_MSG=".gitignore ignores $NAME only with a trailing slash. It ignores this real folder but not the links in linked worktrees. Change the line to /$NAME on the default branch and commit it"
        else
          IGNORE_MSG="git does not ignore $NAME here. Add the line /$NAME to .gitignore on the default branch and commit it"
        fi ;;
    "!"*) IGNORE_MSG="$SRC un-ignores $NAME with the pattern $PATTERN. Remove or change that line on the default branch" ;;
    */) IGNORE_MSG="$NAME is ignored by a pattern that ends in a slash ($PATTERN, $SRC). It ignores this real folder but not the links in linked worktrees. Change it to /$NAME on the default branch and commit it" ;;
  esac
elif [ "$ACTION" != none ] || [ -L "$PLACE" ]; then
  IGNORE_MSG=$(link_ignore_problem)
fi

# With a real folder at the place, git answers for that folder, and the
# answer for the link that replaces it is a prediction from the rules' text.
PREDICTED=0
case "$ACTION" in move|empty-folder) PREDICTED=1 ;; esac
print_ignore() {
  if [ -n "$IGNORE_MSG" ]; then
    if [ "$DRY_RUN" -eq 0 ]; then say "warning: $IGNORE_MSG"
    elif [ "$PREDICTED" -eq 1 ]; then say "ignore, predicted for the link (a real run reports git's answer for it): $IGNORE_MSG"
    else say "ignore: after a real run, $IGNORE_MSG"; fi
  elif [ "$PREDICTED" -eq 1 ] && [ "$DRY_RUN" -eq 1 ]; then
    say "ignore, predicted for the link (a real run reports git's answer for it): git will ignore $NAME"
  else
    say "ignore: git ignores $NAME in this checkout"
  fi
}

if [ "$ACTION" = replace-link ] && [ "$RELINK" -eq 0 ]; then
  DRY_RUN=1   # describe only: this run stops here
  act "replace the link: rm '$PLACE' (the link only), then ln -s '$STORE_P' '$PLACE'"
  print_ignore
  if [ "$DANGLING" -eq 1 ]; then
    stop "replacing a link needs the person's yes; this one points nowhere. On their yes, run this script again with --relink"
  fi
  stop "replacing a link needs the person's yes. Move what they need from $target into the store first; then run this script again with --relink"
fi

# --- Preflight for a move: collisions and links that would change -------------------------

# resolve_target LINK: prints the physical path the link finally reaches;
# fails when it cannot be resolved.
resolve_target() {
  local p="$1" t n=0 d
  while [ -L "$p" ]; do
    n=$((n + 1)); [ "$n" -le 40 ] || return 1
    t=$(readlink -- "$p") || return 1
    case "$t" in /*) p="$t" ;; *) p="$(dirname -- "$p")/$t" ;; esac
  done
  [ -e "$p" ] || return 1
  if [ -d "$p" ]; then physical "$p"; return; fi
  d=$(physical "$(dirname -- "$p")")
  [ -n "$d" ] || return 1
  printf '%s/%s' "${d%/}" "$(basename -- "$p")"
}

COUNT=0
if [ "$ACTION" = move ]; then
  collisions=""
  changing=""
  while IFS= read -r -d '' path; do
    rel="${path#"$PLACE"/}"
    dst="$STORE/$rel"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      if ! { [ -d "$path" ] && [ ! -L "$path" ] && [ -d "$dst" ] && [ ! -L "$dst" ]; }; then
        collisions="${collisions}  ${rel}${NL}"
      fi
    fi
    if [ -L "$path" ]; then
      lt=$(readlink -- "$path")
      reldir=$(dirname -- "$rel")
      why=""
      if ! T=$(resolve_target "$path") || [ -z "$T" ]; then
        why="cannot be resolved"
      elif within "$T" "$PLACE_P"; then
        # Inside the folder: safe only for a relative link whose own spelling
        # is the path it reaches, so it reads the same file after the move.
        case "$lt" in
          /*) why="points into the folder being replaced" ;;
          *) [ "$(normalize "$PLACE_P/$reldir/$lt")" = "$T" ] || why="reaches the folder through another path" ;;
        esac
      elif within "$T" "$TOP_P"; then
        why="points into this checkout"
      elif wt=$(inside_linked_worktree "$T"); then
        why="points into the linked worktree $wt"
      else
        case "$lt" in /*) ;; *) why="is relative and would point somewhere else after the move" ;; esac
      fi
      [ -n "$why" ] && changing="${changing}  ${rel} -> ${lt} (${why})${NL}"
    fi
    { [ -d "$path" ] && [ ! -L "$path" ]; } || COUNT=$((COUNT + 1))
  done < <(find "$PLACE" -mindepth 1 -print0)
  if [ -n "$collisions" ]; then
    say "These paths exist both in $PLACE and in the store:"
    printf '%s' "$collisions"
    stop "nothing was moved. Rename or merge the colliding files by hand, then run this script again"
  fi
  if [ -n "$changing" ]; then
    say "These symbolic links in $PLACE would read something else after the move, depend on a checkout, or cannot be resolved:"
    printf '%s' "$changing"
    stop "nothing was moved. Decide for each link: replace it with a copy of what it points to, rewrite it, or remove it; then run this script again"
  fi
  say "$PLACE is a real folder with $COUNT file(s); they move into the store, and no path collides."
fi

if [ "$ACTION" = move ] && [ "$MOVE_FILES" -eq 0 ]; then
  DRY_RUN=1   # describe only: this run stops here
  [ "$STORE_MISSING" -eq 1 ] && act "create the store: mkdir '$STORE_P'"
  while IFS= read -r -d '' path; do
    act "move: mv -n '$path' '$STORE_P/${path#"$PLACE"/}'"
  done < <(find "$PLACE" -mindepth 1 ! -type d -print0)
  act "remove the emptied folders under $PLACE (rmdir, which removes only empty folders)"
  act "link: ln -s '$STORE_P' '$PLACE'"
  print_ignore
  stop "moving files needs the person's yes. Show them the moves above; on their yes, run this script again with --move-files"
fi

# --- The command that finishes an interrupted run, with absolute paths ---------------------

SCRIPT_P="$(physical "$(dirname -- "$0")")/$(basename -- "$0")"
RERUN="cd $(printf '%q' "$TOP_P") && bash $(printf '%q' "$SCRIPT_P")"
[ "$ARG_NAME_SET" -eq 1 ] && RERUN="$RERUN --name $(printf '%q' "$NAME")"
[ "$ARG_STORE_SET" -eq 1 ] && RERUN="$RERUN --store $(printf '%q' "$STORE_P")"
[ "$MOVE_FILES" -eq 1 ] && RERUN="$RERUN --move-files"
[ "$RELINK" -eq 1 ] && RERUN="$RERUN --relink"
WHERE="The files not yet moved are still in $PLACE, and the ones moved are in the store, provided nothing else wrote to the store during the run"

# --- Record a non-default name or store, before the first write --------------------------

record() {
  act "record: git config --local $1 '$2'"
  [ "$DRY_RUN" -eq 1 ] && return 0
  git -C "$TOP" config --local "$1" "$2" 2>"$TMP/err" \
    || die "could not record $1: $(cat "$TMP/err"). Nothing else was changed. Fix the cause, then run this script again with the same arguments"
}
if [ "$ARG_NAME_SET" -eq 1 ] && [ "$HAVE_REC_NAME" -eq 0 ] && [ "$NAME" != "$DEFAULT_NAME" ]; then
  record working-folder.name "$NAME"
fi
if [ "$ARG_STORE_SET" -eq 1 ] && [ "$HAVE_REC_STORE" -eq 0 ] && { [ -z "$MAIN" ] || [ "$STORE_P" != "$MAIN_P/$NAME" ]; }; then
  record working-folder.store "$STORE_P"
fi

# --- Act -------------------------------------------------------------------------------

ensure_store() {
  [ -d "$STORE_P" ] && return 0
  act "create the store: mkdir '$STORE_P'"
  [ "$DRY_RUN" -eq 1 ] || mkdir -- "$STORE_P" || die "could not create $STORE_P"
}
make_link() {
  act "link: ln -s '$STORE_P' '$PLACE'"
  [ "$DRY_RUN" -eq 1 ] || ln -s -- "$STORE_P" "$PLACE" || die "could not create the link $PLACE"
}
remove_empty_dirs() {
  act "remove the emptied folders under $PLACE (rmdir, which removes only empty folders)"
  [ "$DRY_RUN" -eq 1 ] && return 0
  find "$PLACE" -depth -type d -exec rmdir {} \; 2>/dev/null
  if [ -e "$PLACE" ] || [ -L "$PLACE" ]; then
    partway "$PLACE still holds something after the move; nothing in it was deleted. $WHERE"
  fi
}

case "$ACTION" in
  none) ;;
  create-store) ensure_store ;;
  link) ensure_store; make_link ;;
  empty-folder) ensure_store; remove_empty_dirs; make_link ;;
  replace-link)
    ensure_store
    act "replace the link: rm '$PLACE' (the link only); what it pointed to stays where it is"
    [ "$DRY_RUN" -eq 1 ] || rm -- "$PLACE" || die "could not remove the link $PLACE"
    make_link ;;
  move)
    ensure_store
    [ "$DRY_RUN" -eq 1 ] || MOVING=1
    # Folders first, parents before children, each one a real folder of the store.
    while IFS= read -r -d '' path; do
      rel="${path#"$PLACE"/}"
      dst="$STORE_P/$rel"
      if [ -d "$dst" ] && [ ! -L "$dst" ]; then continue; fi
      act "create folder: mkdir '$dst'"
      [ "$DRY_RUN" -eq 1 ] && continue
      if [ -e "$dst" ] || [ -L "$dst" ]; then
        partway "$dst appeared during the run and is not a real folder. $WHERE"
      fi
      mkdir -- "$dst" || partway "could not create $dst. $WHERE"
    done < <(find "$PLACE" -mindepth 1 -type d -print0)
    while IFS= read -r -d '' path; do
      rel="${path#"$PLACE"/}"
      dst="$STORE_P/$rel"
      act "move: mv -n '$path' '$dst'"
      [ "$DRY_RUN" -eq 1 ] && continue
      parent=$(dirname -- "$dst")
      if [ -L "$parent" ] || [ "$(physical "$parent")" != "$parent" ]; then
        partway "$parent is no longer a real folder inside the store; $path was not moved. $WHERE"
      fi
      if [ -e "$dst" ] || [ -L "$dst" ]; then
        partway "$dst appeared during the run; $path was not moved. $WHERE"
      fi
      # Move from inside the destination folder, naming the leaf relative to it:
      # the working directory stays on that folder even if its path is swapped
      # for a link while mv runs, so the file cannot land outside the store.
      ( cd -- "$parent" 2>/dev/null && [ "$(pwd -P)" = "$parent" ] && mv -n -- "$path" "./${dst##*/}" ) 2>/dev/null
      if [ -L "$parent" ] || [ "$(physical "$parent")" != "$parent" ]; then
        if [ -e "$path" ] || [ -L "$path" ]; then
          partway "$parent changed while $path was being moved; that file was not moved. Something else is writing to the store: stop it first"
        fi
        partway "$parent changed while $path was being moved, and the file is no longer in $PLACE: it may now be outside the store. Something else is writing to the store: stop it, and find the file before you run this script again"
      fi
      if [ -e "$path" ] || [ -L "$path" ] || ! { [ -e "$dst" ] || [ -L "$dst" ]; }; then
        if [ -e "$path" ] || [ -L "$path" ]; then partway "could not move $path; it is still in place. $WHERE"; fi
        partway "$path left $PLACE but is not at $dst. Something else may be writing to the store: find the file before you run this script again"
      fi
    done < <(find "$PLACE" -mindepth 1 ! -type d -print0)
    remove_empty_dirs
    make_link ;;
esac

# After a real run that left a link, report git's answer for the link itself.
if [ "$DRY_RUN" -eq 0 ] && [ "$HERE_IS_STORE" -eq 0 ] && [ -L "$PLACE" ]; then
  PREDICTED=0
  check_ignore
  IGNORE_MSG=$(link_ignore_problem)
fi

say ""
print_ignore
if [ "$DRY_RUN" -eq 1 ]; then say "dry run finished: nothing was changed"; else say "done"; fi
[ -n "$IGNORE_MSG" ] && exit 2
exit 0
