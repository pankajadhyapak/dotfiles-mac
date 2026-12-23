#!/bin/sh
# pre-commit: work repos (remote under github.com/<work.org>) commit with the work email, every other repo with the personal email.
# Run from ~/.config/git/identity/hook.gitconfig. Skip once with --no-verify.
# Not in the repo: work.org in work.gitconfig, the work email in work-user.gitconfig (both gitignored), the personal email in ~/.gitconfig.
dir=$(dirname "$0")
org=$(git config --get work.org)
work=$(git config -f "$dir/work-user.gitconfig" user.email)
personal=$(git config -f "$HOME/.gitconfig" user.email)
email=$(git config user.email)
if [ -n "$org" ] && git remote -v | grep -qiE "github\.com[:/]$org/"; then want=$work; else want=$personal; fi
[ -n "$want" ] || { echo "check-email: no email set for this repo (see $dir/work-user.gitconfig and ~/.gitconfig)" >&2; exit 1; }
[ "$email" = "$want" ] && exit 0
echo "commit email is '$email', but this repo needs '$want'" >&2
echo "fix: git config --local --unset user.email  (or set it to $want)" >&2
exit 1
