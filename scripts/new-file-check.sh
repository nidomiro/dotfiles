#!/usr/bin/env bash
# Finds files in the folders mise deploys per file (symlink-each) that are not
# links into this repo. mise itself ignores them (`mise dot status` says
# "applied"), see mise.md.
#
# For every selected group (mise.local.toml) it scans each deployed folder in
# $HOME recursively and reports regular files that are
#   new         not in the repo and not ignored: candidates to move into the repo
#   not a link  tracked in the repo, but the link was replaced by a real file
#               (e.g. an editor saved over it)
#
# A file counts as ignored when the repo's .gitignore files ignore its repo
# path (group/path/in/home), or when its home-relative path matches a glob in
# new-file-check.ignore next to this script.
#
# Exit status: 0 nothing found, 1 something found, 2 error.
set -euo pipefail
export LC_ALL=C

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ignore_file="$repo/scripts/new-file-check.ignore"
home="${HOME%/}"
cd "$repo"

if ! raw="$(mise config get bootstrap.dotfile_groups 2>/dev/null)"; then
  echo "bootstrap.dotfile_groups is not set; create mise.local.toml first (see README.md)" >&2
  exit 2
fi
groups="$(printf '%s' "$raw" | tr -d '[]" ' | tr ',' '\n')"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# tracked: repo paths of all deployed files; owned: "group<TAB>folder" of the
# folders (home-relative) that hold tracked files
: >"$tmp/tracked"
: >"$tmp/owned"
for g in $groups; do
  if [ ! -d "$g" ]; then
    echo "group $g: no folder in the repo" >&2
    exit 2
  fi
  git -c core.quotepath=off ls-files -- "$g" >>"$tmp/tracked"
  git -c core.quotepath=off ls-files -- "$g" |
    sed "s|^$g/||" | sed -n 's|/[^/]*$||p' | sort -u |
    sed "s|^|$g\t|" >>"$tmp/owned"
done
sort -o "$tmp/tracked" "$tmp/tracked"

# keep only the outermost folders; the scan is recursive
sort -t "$(printf '\t')" -k2 "$tmp/owned" |
  awk -F'\t' '{ for (i = 0; i < n; i++) if (index($2, kept[i] "/") == 1) next; kept[n++] = $2; print }' \
    >"$tmp/outer"

: >"$tmp/found"
while IFS="$(printf '\t')" read -r g dir; do
  target="$home/$dir"
  if [ -L "$target" ]; then
    echo "note: ~/$dir is a link; run \`mise dot apply\` (it should be a folder of links)" >&2
    continue
  fi
  [ -d "$target" ] || continue
  find "$target" -type f ! -type l -print | while IFS= read -r f; do
    printf '%s/%s\n' "$g" "${f#"$home"/}"
  done >>"$tmp/found"
done <"$tmp/outer"
sort -o "$tmp/found" "$tmp/found"

comm -12 "$tmp/found" "$tmp/tracked" >"$tmp/replaced"
comm -23 "$tmp/found" "$tmp/tracked" >"$tmp/candidates"
git check-ignore --stdin <"$tmp/candidates" | sort >"$tmp/ignored" || true
comm -23 "$tmp/candidates" "$tmp/ignored" >"$tmp/new"

patterns=()
if [ -f "$ignore_file" ]; then
  while IFS= read -r line; do
    case "$line" in '' | '#'*) ;; *) patterns+=("$line") ;; esac
  done <"$ignore_file"
fi

status=0
report() { # label, list file
  while IFS= read -r p; do
    rel="${p#*/}"
    skip=0
    for pat in ${patterns[@]+"${patterns[@]}"}; do
      # shellcheck disable=SC2254
      case "$rel" in $pat) skip=1 ;; esac
    done
    if [ "$skip" -eq 0 ]; then
      printf '%-10s ~/%s  (group %s)\n' "$1" "$rel" "${p%%/*}"
      status=1
    fi
  done <"$2"
}
report "not a link" "$tmp/replaced"
report "new" "$tmp/new"

if [ "$status" -eq 0 ]; then
  echo "no new or unlinked files"
fi
exit "$status"
