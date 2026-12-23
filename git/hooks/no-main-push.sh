#!/bin/sh
# pre-push: refuse a push to main or master in work repos (remote under github.com/<work.org>; PRs only).
# $2 is the remote URL; stdin has one line per ref: <local ref> <local sha> <remote ref> <remote sha>.
# Skip once with: git push --no-verify
org=$(git config --get work.org)
[ -n "$org" ] || exit 0
case "$2" in
  *github.com[:/]"$org"/*) ;;
  *) exit 0 ;;
esac
while read -r _ _ remote_ref _; do
  case "$remote_ref" in
    refs/heads/main | refs/heads/master)
      echo "no-main-push: no push to ${remote_ref#refs/heads/} in a work repository. Push a feature branch and open a PR." >&2
      exit 1 ;;
  esac
done
exit 0
