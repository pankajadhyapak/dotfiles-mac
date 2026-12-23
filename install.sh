#!/bin/zsh

echo "Setting up your Mac..."

# Relative paths below (Brewfile, wallpaper.jpg, .macos) resolve from the repo root
cd "${0:A:h}"

source "zsh/.zshenv"

# Create a basic directory
mkdir -p $HOME/code
mkdir -p $HOME/work
mkdir -p $HOME/screenshots
mkdir -p $HOME/.config

sudo -v

# Check for Homebrew and install if we don't have it
if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Update Homebrew recipes
brew update

# Install all our dependencies with bundle (See Brewfile)
# Skipped here only; they stay in the Brewfile:
# - Numbers, Pages, Spark, Xcode (HOMEBREW_BUNDLE_MAS_SKIP)
# - cloudsql-read: a local npm link, not on the registry (bundle has no npm skip list)
grep -v '^npm "cloudsql-read"$' Brewfile |
  HOMEBREW_BUNDLE_MAS_SKIP="409203825 409201541 1176895641 497799835" brew bundle --file=-

#gitconfig
# copied, not linked: tools (gh, git config --global) write machine-specific settings into it
ln -sf "$DOTFILES/git/gitignore" "$HOME/.gitignore"
# global hooks (gitleaks), included from gitconfig
mkdir -p "$XDG_CONFIG_HOME/git"
ln -sf "$DOTFILES/git/hooks.gitconfig" "$XDG_CONFIG_HOME/git/hooks.gitconfig"
# commit email and co-author hooks. identity/work.gitconfig and work-user.gitconfig (work org and email) are gitignored: copy them from the old Mac
ln -sfn "$DOTFILES/git/identity" "$XDG_CONFIG_HOME/git/identity"
[ -f "$HOME/.gitconfig" ] || cp "$DOTFILES/git/gitconfig" "$HOME/.gitconfig"

#docker
# copied, not linked: docker login and docker context use write machine-specific settings into it
mkdir -p "$HOME/.docker"
[ -f "$HOME/.docker/config.json" ] || cp "$DOTFILES/docker/config.json" "$HOME/.docker/config.json"

#kiri (Docker runtime): docker context, ~/.kiri/bin links, builder for docker build.
# --no-profiles: zshrc already sets PATH and DOCKER_HOST; Kiri would write them to ~/.zshrc, which ZDOTDIR skips
KIRI="/Applications/Kiri.app/Contents/MacOS/kiri"
if [ -x "$KIRI" ]; then
  "$KIRI" setup --use --no-profiles
  "$KIRI" build-with kiri
fi

#ghostty
rm -rf "$XDG_CONFIG_HOME/ghostty"
ln -s "$DOTFILES/ghostty" "$XDG_CONFIG_HOME"

#nvim (minimal init.lua; Telescope installs on first start)
rm -rf "$XDG_CONFIG_HOME/nvim"
ln -s "$DOTFILES/nvim" "$XDG_CONFIG_HOME"

#RSCode (a VS Code fork: same settings file as VS Code; its data folder is ~/.rscode)
mkdir -p "$HOME/.rscode/User"
ln -sf "$DOTFILES/vscode.json" "$HOME/.rscode/User/settings.json"

#Vscode
rm -rf "$HOME/Library/Application Support/Code/User/settings.json"
ln -sf "$DOTFILES/vscode.json" "$HOME/Library/Application Support/Code/User/settings.json"

# Zsh
mkdir -p "$XDG_CONFIG_HOME/zsh"
ln -sf "$DOTFILES/zsh/.zshenv" "$HOME"
# also in ZDOTDIR: a parent that exports only ZDOTDIR makes zsh skip ~/.zshenv
ln -sf "$DOTFILES/zsh/.zshenv" "$XDG_CONFIG_HOME/zsh/.zshenv"
ln -sf "$DOTFILES/zsh/zshrc" "$XDG_CONFIG_HOME/zsh/.zshrc"
ln -sf "$DOTFILES/zsh/zsh-aliases" "$XDG_CONFIG_HOME/zsh/zsh-aliases"
ln -sf "$DOTFILES/zsh/zsh-functions" "$XDG_CONFIG_HOME/zsh/zsh-functions"
ln -sf "$DOTFILES/zsh/zsh-prompt" "$XDG_CONFIG_HOME/zsh/zsh-prompt"
# machine-specific settings and secrets live here, never in the repo
touch "$XDG_CONFIG_HOME/zsh/local.zsh" && chmod 600 "$XDG_CONFIG_HOME/zsh/local.zsh"
touch "$XDG_CONFIG_HOME/zsh/secrets.zsh" && chmod 600 "$XDG_CONFIG_HOME/zsh/secrets.zsh"
# hide Apple Terminal session state from fd/ripgrep (Telescope in `ez`)
printf '%s\n' .zsh_sessions/ > "$XDG_CONFIG_HOME/zsh/.ignore"

#Atuin
mkdir -p "$XDG_CONFIG_HOME/atuin"
ln -sf "$DOTFILES/atuin/config.toml" "$XDG_CONFIG_HOME/atuin/config.toml"

#tagwm
mkdir -p "$XDG_CONFIG_HOME/tagwm"
ln -sf "$DOTFILES/tagwm/tagwm.toml" "$XDG_CONFIG_HOME/tagwm/tagwm.toml"

#mole: the whole folder, because Mole saves the whitelist with mv, which replaces a linked file
rm -rf "$XDG_CONFIG_HOME/mole"
ln -s "$DOTFILES/mole" "$XDG_CONFIG_HOME"

#rex: the whole folder, so init.lua finds the local work.lua (gitignored) beside it
rm -rf "$XDG_CONFIG_HOME/rex"
ln -s "$DOTFILES/rex" "$XDG_CONFIG_HOME"

#stablebar (trial bar; tagwm-stream.py feeds it tagwm's state)
rm -rf "$XDG_CONFIG_HOME/stablebar"
ln -s "$DOTFILES/stablebar" "$XDG_CONFIG_HOME"
# widgets/data.json is gitignored, but config.json includes it: an empty module keeps the bar valid
[ -f "$DOTFILES/stablebar/widgets/data.json" ] || echo '{}' > "$DOTFILES/stablebar/widgets/data.json"

#tinycast
mkdir -p "$XDG_CONFIG_HOME/tinycast"
ln -sf "$DOTFILES/tinycast/settings.json" "$XDG_CONFIG_HOME/tinycast/settings.json"

#ardia: the file only; Ardia keeps its CLI plugin in ~/.config/ardia/plugins. A key not in the file keeps its Settings value.
mkdir -p "$XDG_CONFIG_HOME/ardia"
ln -sf "$DOTFILES/ardia/config.json" "$XDG_CONFIG_HOME/ardia/config.json"

#vorssaint: not linked. It applies ~/.config/vorssaint/settings.plist at each launch, over changes not saved to it.
# vorssaint/settings.plist is a manual backup: Settings > Import settings / Export settings.

#finder Quick Actions (right click > Quick Actions): Copy Path, Open in Editor ($GUI_EDITOR in zsh/.zshenv).
# copied, not linked: macOS doesn't register linked workflows reliably
mkdir -p "$HOME/Library/Services"
cp -R "$DOTFILES"/finder/services/*.workflow "$HOME/Library/Services/"
/System/Library/CoreServices/pbs -update

#rgitlight (repositories.json and state.json stay local)
mkdir -p "$XDG_CONFIG_HOME/rgitlight"
ln -sf "$DOTFILES/rgitlight/settings.json" "$XDG_CONFIG_HOME/rgitlight/settings.json"
rm -rf "$XDG_CONFIG_HOME/rgitlight/themes"
ln -s "$DOTFILES/rgitlight/themes" "$XDG_CONFIG_HOME/rgitlight/themes"

#Aersospace
rm -rf "$XDG_CONFIG_HOME/aerospace"
ln -s "$DOTFILES/aerospace" "$XDG_CONFIG_HOME"

#tmux
rm -rf "$XDG_CONFIG_HOME/tmux"
ln -s "$DOTFILES/tmux" "$XDG_CONFIG_HOME"

#sketchybar
rm -rf "$XDG_CONFIG_HOME/sketchybar"
ln -s "$DOTFILES/sketchybar" "$XDG_CONFIG_HOME"
chmod -R +x "$DOTFILES/sketchybar"

touch ${HOME}/.hushlogin

# Copy and set wallpaper
cp wallpaper.jpg ~/Pictures
wallpaper set ~/Pictures/wallpaper.jpg

# Set macOS preferences
source .macos
