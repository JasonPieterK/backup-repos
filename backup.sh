#!/usr/bin/env bash
# Usage: bash backup.sh "<parent folder>" [repo-name ...]
export GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never

# The empty helper clears the configured ones, so only gh supplies credentials.
# safe.directory: exFAT external drives have no file owner, so git refuses them without it.
g() {
  git -c credential.helper= -c 'credential.helper=!gh auth git-credential' \
    -c core.longpaths=true -c 'safe.directory=*' "$@" </dev/null
}

reason() {
  local text line
  text=$(printf '%s\n' "$1" | tr -d '\r')
  line=$(printf '%s\n' "$text" | grep -m1 -E '^(fatal|error):')
  [ -n "$line" ] || line=$(printf '%s\n' "$text" | grep -v '^Cloning into' | grep -m1 .)
  printf '%s' "${line:-unknown error}"
}

# Returns 0 = matches GitHub, 1 = refs differ, 2 = check failed. Sets WHY.
verify() {
  local dir=$1 out expected have missing
  out=$(g -C "$dir" fsck --connectivity-only 2>&1) || { WHY="fsck: $(reason "$out")"; return 2; }
  out=$(g -C "$dir" ls-remote --heads --tags origin 2>&1) || { WHY="ls-remote: $(reason "$out")"; return 2; }
  expected=$(printf '%s\n' "$out" | tr -d '\r' | grep -E $'^[0-9a-f]{40,}\t' | grep -v '\^{}$' |
    sed $'s|\trefs/heads/| refs/remotes/origin/|; s|\t| |')
  [ -n "$expected" ] || return 0
  have=$(g -C "$dir" for-each-ref --format='%(objectname) %(refname)' refs/remotes/origin refs/tags | tr -d '\r')
  missing=$(grep -vxFf <(printf '%s\n' "$have") <(printf '%s\n' "$expected"))
  [ -z "$missing" ] || { WHY="refs differ from GitHub: $(printf '%s\n' "$missing" | head -n1 | cut -d' ' -f2)"; return 1; }
}

is_origin() {
  local url want="github.com/$LOGIN/$2"
  [ -e "$1/.git" ] || return 1
  url=$(g -C "$1" config --get remote.origin.url | tr -d '\r')
  url=${url#https://}
  url=${url#ssh://}
  url=${url#git@}
  url=${url/github.com:/github.com\/}
  url=${url%/}
  url=${url%.git}
  [ "${url,,}" = "${want,,}" ]
}

backup_one() {
  local name=$1 dir="$DEST/$1" partial="$DEST/.partial-$1" out rc

  if [ -e "$dir" ] || [ -L "$dir" ]; then
    is_origin "$dir" "$name" || { echo "FAIL $name: folder exists and is not a clone of this repository"; return; }
    verify "$dir"
    rc=$?
    if [ $rc -eq 0 ]; then echo "KEPT $name"; return; fi
    if [ $rc -eq 1 ]; then
      out=$(g -C "$dir" fetch --tags origin 2>&1) || { echo "FAIL $name: $(reason "$out")"; return; }
      out=$(g -C "$dir" merge --ff-only 2>&1) || { echo "FAIL $name: $(reason "$out")"; return; }
      if verify "$dir"; then echo "UPDATED $name"; return; fi
    fi
    echo "FAIL $name: $WHY"
    return
  fi

  rm -rf -- "$partial"
  if ! out=$(g clone -c core.longpaths=true "https://github.com/$LOGIN/$name.git" "$partial" 2>&1); then
    rm -rf -- "$partial"
    echo "FAIL $name: $(reason "$out")"
    return
  fi
  if ! verify "$partial"; then
    rm -rf -- "$partial"
    echo "FAIL $name: $WHY"
    return
  fi
  out=$(mv -T -- "$partial" "$dir" 2>&1) || { echo "FAIL $name: $(reason "$out")"; return; }
  echo "CLONED $name"
}

die() { echo "ERROR: $*" >&2; exit 1; }

[ -n "${1:-}" ] || { echo 'Usage: bash backup.sh "<parent folder>" [repo-name ...]' >&2; exit 2; }
parent=$1
shift
if command -v cygpath >/dev/null; then parent=$(cygpath -u "$parent"); fi

gh auth status >/dev/null 2>&1 || die "gh is not signed in. Run: gh auth login"
LOGIN=$(gh api user --jq .login | tr -d '\r')
[ -n "$LOGIN" ] || die "cannot read the GitHub user name"
list=$(gh repo list --limit 1000 --json name --jq '.[].name') || die "cannot list the repositories"
list=$(printf '%s\n' "$list" | tr -d '\r')
[ -n "$list" ] || die "the repository list is empty"

names=()
unknown=0
if [ $# -eq 0 ]; then
  mapfile -t names <<<"$list"
else
  for name in "$@"; do
    if grep -qxF -- "$name" <<<"$list"; then
      names+=("$name")
    else
      echo "FAIL $name: not in your repository list"
      unknown=$((unknown + 1))
    fi
  done
fi

DEST="${parent%/}/$(date +%F)"
mkdir -p -- "$DEST" || die "cannot create $DEST"
export DEST LOGIN
export -f g reason verify is_origin backup_one

cloned=0 kept=0 updated=0
if [ ${#names[@]} -gt 0 ]; then
  while IFS= read -r line; do
    echo "$line"
    case $line in
      CLONED\ *) cloned=$((cloned + 1)) ;;
      KEPT\ *) kept=$((kept + 1)) ;;
      UPDATED\ *) updated=$((updated + 1)) ;;
    esac
  done < <(printf '%s\0' "${names[@]}" | xargs -0 -n 1 -P 4 bash -c 'backup_one "$1"' _)
fi

# Counted by difference, so a worker that died without a line still fails the run.
failed=$((${#names[@]} + unknown - cloned - kept - updated))

echo "Destination: $DEST"
echo "Cloned: $cloned  Kept: $kept  Updated: $updated  Failed: $failed"
echo "Total size: $(du -sh -- "$DEST" | cut -f1)"
[ $failed -eq 0 ]
