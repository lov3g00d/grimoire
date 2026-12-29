#!/usr/bin/env bash
# Usage: open-pr.sh <worktree> <start commit> <text file> <changed file>...
# Delivers a finished ticket: one commit with the named files on the ticket's own branch, a push of
# that branch and a pull request. The first line of the text file is the title, the rest the text.
# Called again after a review, it adds one commit to the branch and to the open pull request.
# Exit 1: refused, nothing was published. Exit 2: a step failed, and the last line says which.
set -u
refuse() { printf 'open-pr: refused, nothing was published: %s\n' "$1" >&2; exit 1; }
broken() { printf 'open-pr: failed: %s\n' "$1" >&2; exit 2; }

[ $# -ge 4 ] || { sed -n '2p' "$0" >&2; exit 2; }
here=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null && pwd -P) || exit 2
text=$(realpath -- "$3") && [ -s "$text" ] || refuse "the text file is missing or empty"
cd -- "$1" || refuse "no worktree at $1"
start=$(git rev-parse --verify --quiet "$2^{commit}") || refuse "no commit $2"
shift 3

branch=$(git symbolic-ref --quiet --short HEAD) || refuse "the worktree is on no branch"
[[ $branch =~ ^(fix|feat|test|docs|refactor|chore)/[a-z0-9][a-z0-9-]*$ ]] || refuse "$branch is not the branch of a ticket"

origin=$(git config --get remote.origin.url)
[[ $origin =~ ^(git@github\.com:|https://github\.com/|ssh://git@github\.com/)([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)$ ]] ||
  refuse "origin is not a repository on github.com"
repo=${BASH_REMATCH[2]%.git}
hermes config get skills.config.factory.deliver_to --json 2>/dev/null |
  jq -e --arg repo "$repo" 'type == "array" and index($repo) != null' >/dev/null || refuse "$repo is not in factory.deliver_to"
[ "$(gh api "repos/$repo" --jq .permissions.push 2>/dev/null)" = true ] || refuse "the active gh account cannot push to $repo"
base=$(gh api "repos/$repo" --jq .default_branch) || broken "GitHub did not name the default branch"
[ "$branch" != "$base" ] || refuse "$branch is the default branch"

# Commits below the start would travel with the branch, so they have to be public already.
git fetch --quiet --no-tags "git@github.com:$repo.git" "$base" || broken "$base could not be fetched"
git merge-base --is-ancestor "$start" FETCH_HEAD || refuse "the start commit is not on $base of $repo"

if git cat-file -e "$start:hermes/skills/factory-ticket/SKILL.md" 2>/dev/null; then
  "$here/protected-paths.sh" . "$start" >/dev/null || refuse "the change touches protected files"
fi
grep -qF -- "$HOME" "$text" && refuse "the text names a path of this machine"

for file in "$@"; do [ ! -d "$file" ] || refuse "$file is a folder, name its files"; done

published=$(git ls-remote "git@github.com:$repo.git" "refs/heads/$branch" | cut -f 1) || broken "$branch could not be looked up"
if [ -n "$published" ]; then
  git merge-base --is-ancestor "$published" HEAD 2>/dev/null || refuse "$branch on GitHub has commits this worktree does not have"
fi

title=$(head -n 1 "$text")
body=$(tail -n +2 "$text")
case $(git rev-list --count "${published:-$start}..HEAD") in
  0)
    git add -- "$@" || refuse "a named file does not exist"
    [ -z "$(git diff --name-only; git ls-files --others --exclude-standard)" ] || { git reset --quiet; refuse "the worktree has changes in files you did not name"; }
    if git diff --cached --quiet; then
      [ -n "$published" ] || refuse "there is no change to deliver"
    else
      git commit --quiet -m "$title" || { git reset --quiet; broken "the commit, for example because the signing key is locked"; }
    fi
    ;;
  1) [ -z "$(git status --porcelain)" ] || refuse "the branch has an unpublished commit and the worktree has more changes" ;;
  *) refuse "the branch has more than one unpublished commit" ;;
esac

# The commit can hold more than the names: it may be older than this call, or take in what was already staged.
while IFS= read -r -d '' path; do
  for file in "$@"; do [ "$file" != "$path" ] || continue 2; done
  refuse "the branch changes $path, which you did not name"
done < <(git diff --no-renames --ignore-submodules=none --name-only -z "${published:-$start}" HEAD)
wait $! || broken "the outgoing files could not be listed"

git -c core.hooksPath=/dev/null push --quiet "git@github.com:$repo.git" "HEAD:refs/heads/$branch" || broken "the push of $branch"
url=$(gh pr list --repo "$repo" --head "$branch" --state open --json url --jq '.[0].url // empty') || broken "the list of pull requests"
[ -n "$url" ] || url=$(gh pr create --repo "$repo" --base "$base" --head "$branch" --title "$title" --body "$body") ||
  broken "the pull request; $branch is pushed"
printf '%s\n' "$url"
