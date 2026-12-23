#!/bin/sh
# commit-msg: no Co-authored-by trailer outside work repos (remote under github.com/<work.org>; there an AI co-author line is the rule).
# Run from ~/.config/git/identity/hook.gitconfig. Skip once with --no-verify.
org=$(git config --get work.org)
[ -n "$org" ] && git remote -v | grep -qiE "github\.com[:/]$org/" && exit 0
line=$(grep -iE '^co-authored-by:' "$1" | head -1)
[ -z "$line" ] && exit 0
echo "this repo takes no co-author lines; remove: $line" >&2
exit 1
