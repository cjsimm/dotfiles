#!/bin/bash

BACKUP_ROOT="$HOME/private-docs-backup"
# Globs match paths relative to each checkout, including hidden files.
BACKUP_PATTERNS=('private-docs/**' '.private-docs/**')

set -eo pipefail
umask 077
export GIT_OPTIONAL_LOCKS=0

usage() {
    cat <<'EOF'
Usage: bpd [--dry-run] [--worktrees] [--] TARGET

Copy matching private docs beneath TARGET into an existing backup Git repo.
Relative targets use your invocation directory. Options may follow TARGET.
  --worktrees  Include the same relative target in related checkouts.
  --dry-run    Preview content changes without writing; allow a dirty backup.
  -h, --help   Show this help without checking prerequisites.

Edit BACKUP_ROOT and BACKUP_PATTERNS at the top of scripts/bpd.sh.
No deletions, commits, pushes, scheduling, or secret scanning. Commit or clear
backup changes before copying again. Symlinks and special files are skipped.
EOF
}
die() { printf 'bpd: %s\n' "$*" >&2; exit 1; }
bad_usage() { printf 'bpd: %s\n' "$*" >&2; usage >&2; exit 2; }

dry_run=0
worktrees=0
operands=()
while (($#)); do
    case "$1" in
        -h|--help) usage; exit 0 ;;
        --dry-run) dry_run=1 ;;
        --worktrees) worktrees=1 ;;
        --) shift; operands+=("$@"); break ;;
        -*) bad_usage "Unknown option: $1" ;;
        *) operands+=("$1") ;;
    esac
    shift
done
((${#operands[@]} == 1)) || bad_usage 'Exactly one target directory is required.'
for tool in git rsync find mktemp cmp; do
    command -v "$tool" >/dev/null || die "Required tool not found: $tool"
done
for variable in GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE; do
    [[ -z ${!variable} ]] || die "Unset $variable before running bpd."
done

# Check components before resolving '..', which could conceal a symlink.
no_links() {
    local rest=${1#/} component prefix=
    while [[ -n $rest ]]; do
        component=${rest%%/*}
        if [[ $rest == */* ]]; then rest=${rest#*/}; else rest=; fi
        prefix="$prefix/$component"
        [[ ! -L $prefix ]] || die "Symlink in path: $prefix"
    done
}
physical_directory() {
    no_links "$1"
    [[ -d $1 && -r $1 && -x $1 ]] || die "Not a readable directory: $1"
    (cd -- "$1" && pwd -P)
}
absolute_target=${operands[0]}
[[ $absolute_target == /* ]] || absolute_target="$PWD/$absolute_target"
target=$(physical_directory "$absolute_target")
checkout=$(git -C "$target" rev-parse --show-toplevel) || die 'Target must belong to a Git checkout.'
checkout=$(physical_directory "$checkout")
backup=$(physical_directory "$BACKUP_ROOT")
[[ -w $backup ]] || die "Backup is not writable: $backup"
backup_top=$(git -C "$backup" rev-parse --show-toplevel) || die 'Backup must be an existing non-bare Git checkout.'
[[ $backup == "$backup_top" ]] || die 'BACKUP_ROOT must be the backup checkout root.'
[[ $checkout != "$backup" ]] || die 'Source is the backup repository.'

temporary=$(mktemp -d) || die 'Cannot create temporary workspace.'
lock=
cleanup() {
    [[ -z $lock ]] || rmdir -- "$lock"
    rm -rf -- "$temporary"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
backup_common=$(git -C "$backup" rev-parse --path-format=absolute --git-common-dir)
if ((dry_run)); then
    [[ ! -e $backup_common/bpd.lock ]] || die 'Another bpd run holds the backup lock.'
else
    mkdir -- "$backup_common/bpd.lock" 2>/dev/null || die "Backup is locked; check $backup_common/bpd.lock (remove only after confirming no bpd is running)."
    lock="$backup_common/bpd.lock"
fi
status=$(git -C "$backup" status --porcelain=v1 --untracked-files=all --ignore-submodules=none)
if [[ -n $status ]]; then
    ((dry_run)) || die 'Backup has uncommitted changes; commit or clear them first.'
    printf 'bpd: warning: backup is dirty; preview only.\n' >&2
fi

git -C "$checkout" worktree list --porcelain -z > "$temporary/worktrees"
checkouts=()
while IFS= read -r -d '' record; do
    case "$record" in
        'worktree '*) checkouts+=("${record#worktree }") ;;
        bare) die 'A live, non-bare main checkout is required.' ;;
    esac
done < "$temporary/worktrees"
((${#checkouts[@]})) || die 'Cannot identify the main checkout.'
main=$(physical_directory "${checkouts[0]}")
home=$(cd -- "$HOME" && pwd -P)
case "$main" in
    "$home") group=_home ;;
    "$home"/*)
        group=${main#"$home"/}
        case "$group" in _external|_external/*|_home|_home/*) die 'Repository path conflicts with a reserved backup namespace.' ;; esac ;;
    *) group="_external/${main#/}" ;;
esac
relative_target=
[[ $target == "$checkout" ]] || relative_target=${target#"$checkout"/}
if ((!worktrees)); then checkouts=("$checkout"); fi

# Preflight every selected file before making any destination directories.
destinations=()
manifests=()
sources=()
selected=0
changed=0
: > "$temporary/destination-files"
for source in "${checkouts[@]}"; do
    scope="$source${relative_target:+/$relative_target}"
    no_links "$scope"
    if [[ ! -e $scope && $source != "$checkout" ]]; then
        printf 'Skip missing worktree target: %q\n' "$scope"
        continue
    fi
    scope=$(physical_directory "$scope")
    case "$scope/" in "$backup/"* ) die 'Source lies inside backup.' ;; esac
    case "$backup/" in "$scope/"* ) die 'Backup lies inside source.' ;; esac
    actual_checkout=$(git -C "$scope" rev-parse --show-toplevel)
    [[ $actual_checkout == "$source" ]] || die "Target crosses into a nested repository: $scope"
    if [[ $source == "$main" ]]; then
        identity=main
    else
        source_git=$(git -C "$source" rev-parse --absolute-git-dir)
        identity="worktrees/${source_git##*/}"
    fi
    destination="$backup/$group/$identity"
    for existing in "${destinations[@]}"; do
        [[ $existing != "$destination" ]] || die "Duplicate destination: $destination"
    done
    index=${#destinations[@]}
    manifest="$temporary/files.$index"
    : > "$manifest"
    (cd -- "$scope" && find . -mindepth 1 \( -name .git -o \( -type d -exec test -e '{}/.git' \; \) \) -prune -o ! -type d -print0) > "$temporary/candidates"
    while IFS= read -r -d '' entry; do
        relative="${relative_target:+$relative_target/}${entry#./}"
        matches=0
        for pattern in "${BACKUP_PATTERNS[@]}"; do
            if [[ $relative == $pattern ]]; then matches=1; break; fi
        done
        ((matches)) || continue
        file="$source/$relative"
        if [[ -L $file || ! -f $file ]]; then
            printf 'Skip symlink or special file: %q\n' "$file"
            continue
        fi
        [[ -r $file ]] || die "Unreadable file: $file"
        output="$destination/$relative"
        no_links "$output"
        parent=${output%/*}
        while [[ $parent != "$backup" ]]; do
            [[ ! -e $parent || ( -d $parent && -w $parent && -x $parent ) ]] || die "Destination parent is not a writable directory: $parent"
            parent=${parent%/*}
        done
        [[ ! -e $output || ( -f $output && -w $output && -r $output ) ]] || die "Destination is not a writable ordinary file: $output"
        if git -C "$backup" check-ignore --no-index -q -- "${output#"$backup"/}"; then
            die "Backup Git ignore rules exclude: $output"
        else
            result=$?
            ((result == 1)) || die 'Cannot check backup ignore rules.'
        fi
        printf '%s\0' "$relative" >> "$manifest"
        printf '%s\0' "${output#"$backup"/}" >> "$temporary/destination-files"
        selected=$((selected + 1))
        result=1
        if [[ -e $output ]]; then
            if cmp -s -- "$file" "$output"; then result=0; else
                result=$?
                ((result == 1)) || die "Cannot compare source and backup: $file"
            fi
        fi
        if ((result)); then
            changed=$((changed + 1))
            if ((dry_run)); then printf 'Would copy: %q\n' "$output"; fi
        fi
    done < "$temporary/candidates"
    printf '%q -> %q\n' "$scope" "$destination${relative_target:+/$relative_target}"
    destinations+=("$destination")
    manifests+=("$manifest")
    sources+=("$source")
done
if ((selected == 0)); then
    printf 'Nothing to back up.\n'
    exit 0
fi
if ((dry_run)); then
    printf 'Dry run: %s selected file(s), %s content change(s). Nothing copied.\n' "$selected" "$changed"
    exit 0
fi
for ((index=0; index<${#destinations[@]}; index++)); do
    [[ -s ${manifests[index]} ]] || continue
    mkdir -p -- "${destinations[index]}" || die 'Cannot create destination; backup may be incomplete.'
    # shortcut: files may change during copying; pause writers when a coherent snapshot is needed.
    rsync -rtc --from0 --files-from="${manifests[index]}" -- "${sources[index]}/" "${destinations[index]}/" || die 'Copy failed; backup may be incomplete. Inspect it before committing or clearing changes.'
done
# A copied .gitignore can introduce exclusions that did not exist at preflight.
if git -C "$backup" check-ignore --no-index -z --stdin < "$temporary/destination-files" > "$temporary/ignored"; then
    die 'Copied ignore rules exclude backup files. Backup is incomplete for Git; fix the rules and inspect files before committing.'
else
    result=$?
    ((result == 1)) || die 'Cannot verify backup ignore rules after copying; inspect the backup.'
fi
printf 'Checked %s file(s); %s content change(s). Deleted source files retained. Review and commit the backup manually.\n' "$selected" "$changed"
