# For dotfiles
export XDG_CONFIG_HOME="$HOME/.config"
# For user specific data
export XDG_DATA_HOME="$HOME/.local/share"
# For user cached files
export XDG_CACHE_HOME="$HOME/.cache"
# For user state (history, logs)
export XDG_STATE_HOME="$HOME/.local/state"
# ZSH ROOT DIR
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

export DOTFILES="$HOME/.dotfiles"

export EDITOR="nvim"
export VISUAL="nvim"
# GUI editor for Finder > Quick Actions > Open in Editor (an app name for open -a): RSCode, "Visual Studio Code", Zed
export GUI_EDITOR="RSCode"

#homebrew
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
