#!/bin/bash
set -euo pipefail

project=$(cd -- "$(dirname -- "$0")/../.." && pwd -P)
script="$project/scripts/bpd.sh"
scratch=$(mktemp -d)
scratch=$(cd -- "$scratch" && pwd -P)
trap 'rm -rf -- "$scratch"' EXIT
export HOME="$scratch/home"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
mkdir -p "$HOME/projects" "$scratch/bin"
source_repo="$HOME/projects/source with spaces"
backup="$HOME/private-docs-backup"
first="$HOME/first tree"
missing="$HOME/a missing tree"
last="$HOME/last tree"
git init -q "$source_repo"
git -C "$source_repo" -c user.name=Test -c user.email=test@example.invalid commit -qm initial --allow-empty
git -C "$source_repo" worktree add -q --detach "$missing"
git -C "$source_repo" worktree add -q --detach "$first"
git -C "$source_repo" worktree add -q --detach "$last"
mkdir -p "$source_repo/private-docs/research" "$source_repo/.private-docs" "$first/private-docs/research" "$last/private-docs/research"
printf main > "$source_repo/private-docs/research/note.md"
printf first > "$first/private-docs/research/note.md"
printf last > "$last/private-docs/research/note.md"
printf hidden > "$source_repo/.private-docs/.note"
printf outside > "$source_repo/outside.md"
odd='quote '\'' " $(touch SHOULD_NOT_EXIST) `touch ALSO_NOT` ;'
printf literal > "$source_repo/private-docs/$odd"

run() { bash "$script" "$@" > "$scratch/output" 2>&1; }
expect_failure() {
    local expected=$1
    shift
    local result=0
    "$@" > "$scratch/output" 2>&1 || result=$?
    if [[ $result != "$expected" ]]; then
        cat "$scratch/output" >&2
        printf 'Expected status %s, got %s: %s\n' "$expected" "$result" "$*" >&2
        exit 1
    fi
}
contains() { grep -Fq -- "$1" "$scratch/output" || { cat "$scratch/output" >&2; exit 1; }; }
commit_backup() {
    git -C "$backup" add -A
    git -C "$backup" -c user.name=Test -c user.email=test@example.invalid commit -qm checkpoint --allow-empty
}

# Usage and prerequisites never create a backup repository.
run --help
expect_failure 2 bash "$script"
expect_failure 2 bash "$script" --unknown "$source_repo"
expect_failure 2 bash "$script" "$source_repo" "$first"
expect_failure 1 env PATH=/nonexistent /bin/bash "$script" "$source_repo"
expect_failure 1 bash "$script" "$source_repo"
[[ ! -e $backup ]]
git init -q "$backup"
expect_failure 1 bash "$script" "$HOME/projects"
expect_failure 1 bash "$script" "$backup"

# Dry run is immutable, real copies stay scoped, and each checkout is separate.
before=$(git -C "$backup" status --porcelain --untracked-files=all)
run --dry-run --worktrees "$source_repo/private-docs/research"
[[ $(git -C "$backup" status --porcelain --untracked-files=all) == "$before" ]]
[[ ! -e $backup/projects ]]
contains 'Skip missing worktree target'
run --worktrees "$source_repo/private-docs/research"
base="$backup/projects/source with spaces"
first_id=$(basename "$(git -C "$first" rev-parse --absolute-git-dir)")
last_id=$(basename "$(git -C "$last" rev-parse --absolute-git-dir)")
[[ $(cat "$base/main/private-docs/research/note.md") == main ]]
[[ $(cat "$base/worktrees/$first_id/private-docs/research/note.md") == first ]]
[[ $(cat "$base/worktrees/$last_id/private-docs/research/note.md") == last ]]
[[ ! -e $base/main/.private-docs ]]
[[ $(git -C "$backup" rev-list --all --count) == 0 ]]
expect_failure 1 bash "$script" "$source_repo"
contains 'uncommitted'
run --dry-run "$source_repo"
contains 'dirty'
commit_backup
run "$source_repo"
[[ $(cat "$base/main/.private-docs/.note") == hidden ]]
[[ $(cat "$base/main/private-docs/$odd") == literal ]]
[[ ! -e $base/main/outside.md ]]
[[ ! -e $source_repo/SHOULD_NOT_EXIST && ! -e $source_repo/ALSO_NOT ]]
commit_backup

# Retain deleted source docs; checksum detects equal-size, equal-mtime changes.
touch -r "$source_repo/private-docs/research/note.md" "$scratch/timestamp"
printf MAIN > "$source_repo/private-docs/research/note.md"
touch -r "$scratch/timestamp" "$source_repo/private-docs/research/note.md"
rm -- "$source_repo/.private-docs/.note"
run "$source_repo"
[[ $(cat "$base/main/private-docs/research/note.md") == MAIN ]]
[[ $(cat "$base/main/.private-docs/.note") == hidden ]]
commit_backup

# Links never escape scope; nested repos and special files are excluded.
ln -s "$scratch" "$source_repo/private-docs/link"
mkfifo "$source_repo/private-docs/pipe"
git init -q "$source_repo/private-docs/nested"
printf excluded > "$source_repo/private-docs/nested/secret"
run "$source_repo"
contains 'Skip symlink or special file'
[[ ! -e $base/main/private-docs/link && ! -e $base/main/private-docs/pipe && ! -e $base/main/private-docs/nested ]]
expect_failure 1 bash "$script" "$source_repo/private-docs/link"
expect_failure 1 bash "$script" "$source_repo/private-docs/link/../research"
contains 'Symlink'
run "$source_repo/.private-docs"
contains 'Nothing to back up'

# Guards fail before copying and protect tracked destination links too.
printf 'projects/\n' > "$backup/.gitignore"
commit_backup
expect_failure 1 bash "$script" "$source_repo"
contains 'ignore rules'
rm -- "$backup/.gitignore"
commit_backup
mv -- "$base/main/private-docs/research" "$scratch/saved-research"
ln -s "$scratch/saved-research" "$base/main/private-docs/research"
commit_backup
expect_failure 1 bash "$script" "$source_repo"
contains 'Symlink'
rm -- "$base/main/private-docs/research"
mv -- "$scratch/saved-research" "$base/main/private-docs/research"
commit_backup
mkdir "$backup/.git/bpd.lock"
expect_failure 1 bash "$script" "$source_repo"
contains 'locked'
rmdir "$backup/.git/bpd.lock"
[[ ! -e $backup/.git/bpd.lock ]]

# File/directory collisions and nested backup locations fail before copying.
mv -- "$base/main/private-docs/research/note.md" "$scratch/saved-note"
mkdir "$base/main/private-docs/research/note.md"
printf collision > "$base/main/private-docs/research/note.md/keep"
commit_backup
expect_failure 1 bash "$script" "$source_repo"
contains 'ordinary file'
rm -- "$base/main/private-docs/research/note.md/keep"
rmdir "$base/main/private-docs/research/note.md"
mv -- "$scratch/saved-note" "$base/main/private-docs/research/note.md"
commit_backup
git init -q "$source_repo/private-docs-backup"
expect_failure 1 env HOME="$source_repo" bash "$script" "$source_repo"
contains 'inside source'

# External repositories use a separate absolute-path namespace.
mkdir -p "$scratch/external-home"
git init -q "$scratch/external-home/private-docs-backup"
env HOME="$scratch/external-home" bash "$script" "$source_repo/private-docs/research" > "$scratch/output" 2>&1
[[ -f $scratch/external-home/private-docs-backup/_external/${source_repo#/}/main/private-docs/research/note.md ]]

# Both Just entry points preserve invocation cwd and literal arguments.
(
    cd -- "$source_repo/private-docs"
    just --justfile "$project/justfile" --working-directory . bpd --dry-run "./$odd" > "$scratch/output" 2>&1 && exit 1
    contains 'directory'
    just --justfile "$project/justfile" --working-directory . bpd --dry-run ./research > "$scratch/output" 2>&1
    contains 'research'
)
(
    cd -- "$project/scripts"
    just bpd --dry-run "$source_repo/private-docs" > "$scratch/output" 2>&1
    contains 'Dry run'
    just bpd --help > "$scratch/output" 2>&1
    contains 'Usage: bpd'
)
expect_failure 2 just --justfile "$project/justfile" bpd

# A copy failure leaves the previous committed backup available and no lock.
printf '#!/bin/sh\nexit 23\n' > "$scratch/bin/rsync"
chmod +x "$scratch/bin/rsync"
expect_failure 1 env PATH="$scratch/bin:$PATH" bash "$script" "$source_repo"
contains 'incomplete'
[[ ! -e $backup/.git/bpd.lock ]]
[[ $(cat "$base/main/private-docs/research/note.md") == MAIN ]]

# Incoming .gitignore files cannot silently hide newly collected documents.
printf 'new.md\n' > "$source_repo/private-docs/.gitignore"
printf new > "$source_repo/private-docs/new.md"
expect_failure 1 bash "$script" "$source_repo"
contains 'Copied ignore rules'
[[ -f $base/main/private-docs/new.md ]]
printf 'bpd integration checks passed.\n'
