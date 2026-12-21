#!/bin/bash
set -euo pipefail

# Get absolute path to dotfiles directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES="$SCRIPT_DIR"

link() {
  from="$1"
  to="$2"

  # Skip if already correctly linked
  if [[ -L "$to" && "$(readlink "$to")" == "$from" ]]; then
    echo "✓ Already linked: $to"
    return 0
  fi

  # Create parent directory if needed
  mkdir -p "$(dirname "$to")"

  # Backup existing file if not a symlink
  if [[ -e "$to" && ! -L "$to" ]]; then
    backup="$to.backup.$(date +%s)"
    echo "⚠ Backing up existing file to: $backup"
    mv "$to" "$backup"
  fi

  echo "→ Linking '$from' to '$to'"
  rm -f "$to"
  ln -s "$from" "$to"
}

run_if_exists() {
  local script="$1"
  if [[ -f "$DOTFILES/$script" ]]; then
    echo "Running $script..."
    bash "$DOTFILES/$script"
  else
    echo "⚠ Skipping $script (not found)"
  fi
}

run_if_exists "osx/setup.sh"
run_if_exists "homebrew/install.sh"

link "$DOTFILES/home/Brewfile" "$HOME/Brewfile"

if [[ -f "$HOME/Brewfile" ]]; then
  echo "Installing Homebrew packages from Brewfile..."
  # Homebrew refuses formulae from third-party taps until they are trusted.
  brew tap atlassian/acli
  brew trust --formula atlassian/acli/acli
  brew bundle --file="$HOME/Brewfile"
fi

if ! gh extension list | grep -q github/gh-stack; then
  echo "Installing gh extension github/gh-stack..."
  gh extension install github/gh-stack
fi

run_if_exists "homebrew/language-dependencies.sh"

for location in $(find home -maxdepth 1 -type f -name '.*'); do
  file="${location##*/}"
  file="${file%.sh}"
  link "$DOTFILES/$location" "$HOME/$file"
done

link "$DOTFILES/nvim/init.lua" "$HOME/.config/nvim/init.lua"
link "$DOTFILES/nvim/lua" "$HOME/.config/nvim/lua"
link "$DOTFILES/home/.config/starship.toml" "$HOME/.config/starship.toml"
link "$DOTFILES/home/.config/herdr-app/keys.json" "$HOME/.config/herdr-app/keys.json"
link "$DOTFILES/home/.config/herdr-app/settings.json" "$HOME/.config/herdr-app/settings.json"
link "$DOTFILES/home/.config/herdr-app/themes/one-dark.json" "$HOME/.config/herdr-app/themes/one-dark.json"
link "$DOTFILES/home/.config/herdr-app/themes/warm.json" "$HOME/.config/herdr-app/themes/warm.json"
link "$DOTFILES/home/.config/herdr-app/layouts/desk.json" "$HOME/.config/herdr-app/layouts/desk.json"
link "$DOTFILES/home/.config/herdr-app/layouts/desk.svg" "$HOME/.config/herdr-app/layouts/desk.svg"
link "$DOTFILES/home/.config/herdr-app/mods/new-space" "$HOME/.config/herdr-app/mods/new-space"
link "$DOTFILES/home/.config/herdr-app/mods/new-space-here" "$HOME/.config/herdr-app/mods/new-space-here"
link "$DOTFILES/home/.config/herdr-app/mods/chrome" "$HOME/.config/herdr-app/mods/chrome"
link "$DOTFILES/home/.config/herdr-app/mods/busy-agents" "$HOME/.config/herdr-app/mods/busy-agents"
link "$DOTFILES/home/.config/herdr-app/mods/tabs-attached" "$HOME/.config/herdr-app/mods/tabs-attached"
link "$DOTFILES/home/.config/herdr-app/mods/repo-spaces" "$HOME/.config/herdr-app/mods/repo-spaces"
link "$DOTFILES/home/.config/herdr-app/mods/close" "$HOME/.config/herdr-app/mods/close"
link "$DOTFILES/home/.config/agents/settings.json" "$HOME/.claude/settings.json"
# herdr sends cmd-k as ctrl+space, push-to-talk in claude and copilot (see herdr-app/keys.json)
link "$DOTFILES/home/.config/agents/keybindings.json" "$HOME/.claude/keybindings.json"
link "$DOTFILES/home/.config/agents/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
link "$DOTFILES/home/.config/agents/AGENTS.md" "$HOME/.claude/AGENTS.md"
link "$DOTFILES/home/.config/agents/RTK.md" "$HOME/.claude/RTK.md"
link "$DOTFILES/home/.config/copilot/settings.json" "$HOME/.copilot/settings.json"
link "$DOTFILES/home/.config/antigravity/keybindings.json" "$HOME/.gemini/antigravity-cli/keybindings.json"
link "$DOTFILES/home/.config/codex/config.toml" "$HOME/.codex/config.toml"
# Work account config dirs, named after $WORK_DIR (set in ~/.zshrc.local)
if [ -n "${WORK_DIR:-}" ]; then
  link "$DOTFILES/home/.config/agents/keybindings.json" "$HOME/.claude-${WORK_DIR##*/}/keybindings.json"
  link "$DOTFILES/home/.config/copilot/settings.json" "$HOME/.copilot-${WORK_DIR##*/}/settings.json"
fi

for skill in "$DOTFILES/home/.config/agents/skills"/*; do
  skill_name="$(basename "$skill")"
  link "$skill" "$HOME/.claude/skills/$skill_name"
done

