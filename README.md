# macOS dotfiles

### Using

- [AeroSpace](https://github.com/nikitabobko/AeroSpace) — tiling window manager
- [SketchyBar](https://github.com/FelixKratz/SketchyBar) — top bar
- [Ghostty](https://ghostty.org) — terminal, with [tmux](https://github.com/tmux/tmux)
- zsh — no framework; plugins are cloned on first start
- [Atuin](https://atuin.sh) — shell history
- Kiri — Docker runtime
- [catppuccin theme](https://github.com/catppuccin/catppuccin)

## Install

```sh
xcode-select --install
sudo softwareupdate --install-rosetta --agree-to-license
git clone https://github.com/pankajadhyapak/dotfiles-mac.git ~/.dotfiles
~/.dotfiles/install.sh
```

`install.sh` installs Homebrew if it's missing, runs `brew bundle`, links every config below,
sets the wallpaper and applies the macOS defaults in `.macos`. It is safe to re-run.

Dev dependencies (PHP tools, Terraform, Go via gobrew): `./dev.sh`

## Layout

| Repo | Linked to |
|---|---|
| `zsh/zshrc`, `zsh-aliases`, `zsh-functions`, `zsh-prompt` | `~/.config/zsh/` (`zshrc` → `.zshrc`) |
| `zsh/.zshenv` | `~/.zshenv` |
| `ghostty/` | `~/.config/ghostty` |
| `tmux/` | `~/.config/tmux` |
| `aerospace/` | `~/.config/aerospace` |
| `sketchybar/` | `~/.config/sketchybar` |
| `atuin/config.toml` | `~/.config/atuin/config.toml` |
| `tagwm/tagwm.toml` | `~/.config/tagwm/tagwm.toml` |
| `rex/` | `~/.config/rex` (`init.lua`: shared helpers and the Claude tab action; `work.lua`, the work actions, is local and not tracked) |
| `stablebar/` | `~/.config/stablebar` (StableBar bar; `tagwm-stream.py` streams tagwm's tags, layout and focused app to it) |
| `tinycast/settings.json` | `~/.config/tinycast/settings.json` |
| `ardia/config.json` | `~/.config/ardia/config.json` (Ardia applies it at launch and on change; work site searches stay in Settings) |
| `mole/` | `~/.config/mole` (only `whitelist` is tracked) |
| `rgitlight/themes/` | `~/.config/rgitlight/themes` |
| `rgitlight/settings.json` | `~/.config/rgitlight/settings.json` |
| `docker/config.json` | `~/.docker/config.json` (copied when missing, not linked) |
| `git/gitignore` | `~/.gitignore` |
| `git/hooks.gitconfig` | `~/.config/git/hooks.gitconfig` (gitleaks pre-commit, no push to main or master in work repos) |
| `git/identity` | `~/.config/git/identity` (commit email and co-author hooks; `work.gitconfig` and `work-user.gitconfig` hold the work org and email and are gitignored, so copy them by hand) |
| `git/gitconfig` | copied to `~/.gitconfig` only if it doesn't exist |
| `vscode.json` | VS Code `settings.json` |
| `vscode.json` | RSCode `settings.json` |
| `nvim/` | `~/.config/nvim` (minimal `init.lua`, Telescope only) |

## Machine-specific settings and secrets

Anything that belongs to one machine — work aliases, project variables — goes in
`~/.config/zsh/local.zsh`. Secrets (API keys, tokens) go in `~/.config/zsh/secrets.zsh`.
`zshrc` sources both last, in that order. `install.sh` creates both with `chmod 600`. Neither is committed.

Three files are deliberately not tracked: `local.zsh`, `secrets.zsh` and `sketchybar/plugins/data.sh`
(the `data` bar item stays blank without it).

### Work git identity

The work GitHub org and the work email stay out of the repo, in two gitignored files in `git/identity/`.
Without them, every repo counts as personal: commits use the personal email from `~/.gitconfig`, and
the push block for main and master doesn't run. Copy them from the old Mac, or create them:

```sh
org=my-work-org          # the GitHub org of the work repos
email=me@work.example    # the work commit email

cat > ~/.dotfiles/git/identity/work.gitconfig <<EOF
[work]
	org = $org
[includeIf "hasconfig:remote.*.url:https://github.com/$org/**"]
	path = work-user.gitconfig
[includeIf "hasconfig:remote.*.url:git@github.com:$org/**"]
	path = work-user.gitconfig
EOF

cat > ~/.dotfiles/git/identity/work-user.gitconfig <<EOF
[user]
	email = $email
EOF
```

Check it in a work repo: `git config work.org` prints the org, and `git config user.email` prints the work email.

## Keys

| Keys | Action |
|---|---|
| `cmd-1` … `cmd-0` | AeroSpace: go to workspace 1–10 |
| `hyper-1` … `hyper-0` | AeroSpace: move window to workspace and follow |
| `alt-h/j/k/l` | AeroSpace: focus; with `shift` move, with `ctrl` join |
| `alt-r` | AeroSpace: resize mode (`h/j/k/l`, `esc` to leave) |
| `ctrl-b` | tmux prefix; Ghostty's `cmd` shortcuts send prefix combos (see `ghostty/config`) |
| `ctrl-e` | zsh: edit the command line in `$EDITOR` |

## Docker

```sh
# Delete any configuration from previous installs
rm -rf ~/.docker/config.json
```

Kiri (a Homebrew cask) runs Docker. `DOCKER_HOST` points at Kiri's socket (set in `zshrc`).

## Maintenance

```sh
brewdump   # alias: refresh the Brewfile, without Go tools
update                           # alias: brew update, upgrade, cleanup
```

## Slack theme

```
#1E1E2E,#CBA6F7,#00FF2A,#EBA0AC
```
