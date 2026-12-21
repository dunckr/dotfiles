dotfiles="$HOME/dotfiles"

# completions: one compinit, with the full check at most once a day. Two
# compinits with different fpaths rebuilt the dump on every shell (~0.6s),
# which Herdr pays before each agent, tab and pane.
: ${HOMEBREW_PREFIX:=/opt/homebrew}
if [[ -d $HOMEBREW_PREFIX ]]; then
  FPATH=$HOMEBREW_PREFIX/share/zsh-completions:$HOMEBREW_PREFIX/share/zsh/site-functions:$FPATH
fi
autoload -Uz compinit
fresh_dump=(~/.zcompdump(N.mh-24))
if (( $#fresh_dump )); then compinit -C; else compinit; fi
unset fresh_dump

# locals
[ -s "$HOME/.zshrc.local" ] && . "$HOME/.zshrc.local"

# nodenv - lazy loaded for faster shell startup
if which nodenv > /dev/null; then
  export PATH="$HOME/.nodenv/shims:$PATH"

  nodenv() {
    unset -f nodenv node npm npx
    eval "$(command nodenv init -)"
    nodenv "$@"
  }

  node() {
    unset -f nodenv node npm npx
    eval "$(command nodenv init -)"
    node "$@"
  }

  npm() {
    unset -f nodenv node npm npx
    eval "$(command nodenv init -)"
    npm "$@"
  }

  npx() {
    unset -f nodenv node npm npx
    eval "$(command nodenv init -)"
    npx "$@"
  }
fi

# pnpm
if [ -f ~/.pnpm-completion.zsh ]; then
  source ~/.pnpm-completion.zsh
fi

# rbenv - lazy loaded for faster shell startup
if which rbenv > /dev/null; then
  export PATH="$HOME/.rbenv/shims:$PATH"

  rbenv() {
    unset -f rbenv ruby gem bundle
    eval "$(command rbenv init -)"
    rbenv "$@"
  }

  ruby() {
    unset -f rbenv ruby gem bundle
    eval "$(command rbenv init -)"
    ruby "$@"
  }

  gem() {
    unset -f rbenv ruby gem bundle
    eval "$(command rbenv init -)"
    gem "$@"
  }

  bundle() {
    unset -f rbenv ruby gem bundle
    eval "$(command rbenv init -)"
    bundle "$@"
  }
fi

# pyenv - lazy loaded for faster shell startup
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

if command -v pyenv 1>/dev/null 2>&1; then
  export PATH="$PYENV_ROOT/shims:$PATH"

  pyenv() {
    unset -f pyenv python pip pip3
    eval "$(command pyenv init -)"
    pyenv "$@"
  }

  python() {
    unset -f pyenv python pip pip3
    eval "$(command pyenv init -)"
    python "$@"
  }

  pip() {
    unset -f pyenv python pip pip3
    eval "$(command pyenv init -)"
    pip "$@"
  }

  pip3() {
    unset -f pyenv python pip pip3
    eval "$(command pyenv init -)"
    pip3 "$@"
  }
fi

export EDITOR=nvim
# herdr draws kitty images but claude code doesn't detect it
export CLAUDE_CODE_FORCE_TERMINAL_IMAGES=1

# aliases
alias ..='cd ..'
alias cd..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
alias ~='cd ~'

alias cp="cp -v"
alias mv="mv -v"
alias du="du -cksh"

# Modern Rust replacements
alias cat='bat'
alias ls='eza --group-directories-first'
alias find='fd'
# Note: NOT aliasing grep to rg - too many compatibility issues
# To use original commands when needed: \cat, \ls, \find or command cat, command ls, command find
# Use modern regexps for sed, i.e. "(one|two)", not "\(one\|two\)"
alias sed="sed -E"
# Just print request/response headers
alias curl="curl --verbose"
# Use modern regexps for grep, and do show color when `grep` is the final
# command, but don't when piping to something else, because the added color
# codes will mess up the expected input.
alias grep="egrep --color=auto"
alias mkdir="\mkdir -p"

# IP
alias ip="dig +short myip.opendns.com @resolver1.opendns.com"
alias localip="ipconfig getifaddr en0"
alias ips="ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"

# system
alias battery="pmset -g batt"
alias diskspace_report="df -P -kHl"

# git
alias g="git"
alias gb="git branch "
alias gbc="git branch --show-current && echo 'copied!' && git branch --show-current | pbcopy"
alias gco="git checkout "
alias gaa="git add -v -A"
alias gc="git commit -v"
alias gcm="git commit -v -m 'WIP' --no-verify"
alias gd="git diff-index --quiet HEAD -- || clear; git --no-pager diff --patch-with-stat"
alias gdf="git diff --color --color-words --abbrev"
alias gf="git fetch"
alias gauth="gcloud auth login && gcloud auth application-default login"
alias gl="git log"
alias glog="git log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --"
alias gp="git push"
gpr() {
  git fetch origin main && git push -u origin "$(git branch --show-current)" && gh pr create -f -B main && gh pr view --web
}
gprd() {
  git fetch origin main && git push -u origin "$(git branch --show-current)" && gh pr create -f -B main --draft && gh pr view --web
}
alias grc="git rebase --continue"

# lock the screen but keep processes running
alias lock="$dotfiles/bin/lock"

alias gsclone="git clone --depth=1"
alias gst="git status"
alias gup="git pull"

alias glast="echo 'copied!' && git log -1 --pretty=%B | tr -d '\n' | pbcopy"
gprune() {
  local base dry_run=false
  [[ "$1" == "-n" ]] && dry_run=true
  for b in main master; do
    if git show-ref --verify --quiet "refs/remotes/origin/$b"; then
      base=$b
      break
    fi
  done
  if [[ -z "$base" ]]; then
    echo "gprune: could not detect default branch (main/master)"
    return 1
  fi
  echo "Pruning branches merged into $base..."
  git checkout -q "$base" && git for-each-ref refs/heads/ "--format=%(refname:short)" | while read branch; do
    local mergeBase
    mergeBase=$(git merge-base "$base" "$branch") || continue
    [[ $(git cherry "$base" $(git commit-tree $(git rev-parse "$branch^{tree}") -p "$mergeBase" -m _)) == "-"* ]] || continue
    if $dry_run; then
      echo "$branch is merged and can be deleted"
    else
      git branch -D "$branch"
    fi
  done
}
alias commithelp="echo '
^--^  ^------------^
|     |
|     +-> Summary in present tense.
|
+-------> Type: build, chore, ci, docs, feat, fix, perf, refactor, revert, style, or test

feat: new feature for the user, not a new feature for build script
fix: a bug fix
docs: changes to the documentation only
style: formatting, white-space, etc; no production code change
refactor: code change that does not fix a bug or add a feature, eg. renaming a variable
perf: code change that improves performance
test: adding missing tests, refactoring tests; no production code change
build: change that affects the build system or external dependencies (example scopes: gulp, npm)
ci: change to the CI configuration files and scripts
chore: change that does not modify src or test files
revert: reverts a previous commit
'"

# pip
alias pip3update='pip3 list -o | cut -f 1 -d " " | xargs -n 1 pip3 install --upgrade'

# brew
alias cask='brew cask'
alias macupdate='softwareupdate -i -a;'
alias update='brew -v update; brew -v upgrade; brew cleanup; brew cleanup --cask; brew prune; npm install npm -g; npm update -g; pip3update; gem update --system -f; gem update -f; vim +PlugUpdate +PlugUpgrade +UpdateRemotePlugins +qall;'

# applications
alias chrome="/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome"
alias idea='function __idea() { /Applications/IntelliJ\ IDEA.app/Contents/MacOS/idea "$@"; unset -f __idea; }; __idea'

# shorthands
alias cls="clear"

# vagrant
alias vu="vagrant up && vagrant ssh"
alias vk="vagrant halt -f"

# neovim
alias vim="nvim"
alias v="nvim"

# tmux
alias mux="tmuxinator"

# docker
alias dm="docker machine"
alias dc="docker compose"
alias dcr="docker compose run --rm"
alias dcrp="docker compose run --rm --service-ports"
alias denv='function __denv() { eval "$(dm env $@)"; unset -f __denv; }; __denv'
alias dopen='function __dopen() { eval "$(open http://`docker machine ip $@`)"; unset -f __dopen; }; __dopen'
alias dclean='docker rmi $(docker images --filter dangling=true)'
alias ddestroy='docker rmi $(docker images -a -q)'
alias dprune='docker image prune -a -f && docker container prune -f && docker volume prune -f'
alias dvolumeprunef='docker volume ls -q | xargs -r docker volume rm -f'
alias dca='function __dca() { docker attach --sig-proxy=false --detach-keys=ctrl-c $(docker compose ps -q "$1"); unset -f __dca; }; __dca'
alias dkill='pkill -f docker'

# kubernetes
alias k="kubectl"

# node
alias p="pnpm"
alias t="tsx"
alias tc="tsc --pretty --noEmit --watch"
alias pall="pnpm run --if-present lint && pnpm run --if-present typecheck && pnpm run --if-present format && pnpm run --if-present test"
alias pfmt="$dotfiles/bin/format-branch"
alias pfmtb="$dotfiles/bin/format-branch-base"
export COREPACK_ENABLE_AUTO_PIN=0

# ruby
alias critic="rubycritic -f console && sandi_meter -d || true && rails_best_practices"
alias secret_key="ruby -e \"require 'securerandom';puts SecureRandom.hex(64)\""

# go
export PATH=$PATH:/usr/local/opt/go/libexec
export PATH=$PATH:${GOPATH:-$HOME/go}/bin

# commands
alias serve="python -m http.server"
alias killall='pkill -f node Python bash nvim ruby ngrok spring postgres'
alias killchrome='pkill -f "Google Chrome"'
alias killfirefox='pkill -f Firefox'
alias killnode="ps -ef | grep 'node' | grep -v grep | awk '{print $2}' | xargs -r kill -9"
alias killruby="ps -ef | grep 'ruby' | grep -v grep | awk '{print $2}' | xargs -r kill -9"
alias killios='pkill -f "Simulator"'
alias killfirebase='pkill -f "firebase" 2>/dev/null; lsof -t -i:4000 -i:4400 -i:4500 -i:5000 -i:5001 -i:8080 -i:8085 -i:9000 -i:9099 -i:9199 -i:9299 2>/dev/null | sort -u | xargs -r kill -9 2>/dev/null'
kport() {
  if [[ -n "$1" ]]; then
    kill -9 $(lsof -t -i:"$1")
  else
    local pids
    pids=$(
      lsof -iTCP -sTCP:LISTEN -P -n \
        | awk 'NR>1 { n=split($9, a, ":"); printf "%-6s  %-8s  %s\n", a[n], $2, $1 }' \
        | sort -n \
        | fzf -m --header="PORT    PID       COMMAND" \
               --prompt="kill port> " \
               --preview='ps -p {2} -o pid,user,%cpu,%mem,etime,args= 2>/dev/null' \
               --preview-window=bottom:3:wrap \
        | awk '{print $2}'
    )
    [[ -n "$pids" ]] && echo "$pids" | sort -u | xargs kill -9
  fi
}
alias largest='function _largest() { command find . -name "*.$@" | xargs wc -l | sort -nr -k5 | head -n 25; unset -f _largest; }; _largest'
alias linecount='cloc --exclude-dir=__test__,__tests__,test,spec,node_modules,dist,yarn.lock,package.json,package-lock.json'
alias timestamp=date +%s

# zoxide - smart cd replacement
eval "$(zoxide init zsh)"

# starship
eval "$(starship init zsh)"

# zsh
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-history-substring-search/zsh-history-substring-search.zsh
bindkey '^[OA' history-substring-search-up
bindkey '^[OB' history-substring-search-down
# zsh-syntax-highlighting must be sourced last
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# One Dark Vivid, same palette as ~/.config/starship.toml. The plugins default to
# raw ANSI names, which the terminal renders with its own harsh red/green, so
# every style is pinned to an explicit hex instead.
one_dark_red="#ef596f"
one_dark_green="#89ca78"
one_dark_yellow="#e5c07b"
one_dark_blue="#61afef"
one_dark_purple="#d55fde"
one_dark_cyan="#2bbac5"
one_dark_fg="#abb2bf"
one_dark_grey="#5c6370"
one_dark_orange="#d19a66"

typeset -gA ZSH_HIGHLIGHT_STYLES

# A mistyped command still reads as wrong, just in the theme's salmon
ZSH_HIGHLIGHT_STYLES[unknown-token]="fg=$one_dark_red"

# Runnable things: commands, builtins, functions, aliases
ZSH_HIGHLIGHT_STYLES[command]="fg=$one_dark_green"
ZSH_HIGHLIGHT_STYLES[builtin]="fg=$one_dark_green"
ZSH_HIGHLIGHT_STYLES[function]="fg=$one_dark_green"
ZSH_HIGHLIGHT_STYLES[alias]="fg=$one_dark_green"
ZSH_HIGHLIGHT_STYLES[suffix-alias]="fg=$one_dark_green"
ZSH_HIGHLIGHT_STYLES[global-alias]="fg=$one_dark_green"
ZSH_HIGHLIGHT_STYLES[hashed-command]="fg=$one_dark_green"
ZSH_HIGHLIGHT_STYLES[precommand]="fg=$one_dark_green,italic"
ZSH_HIGHLIGHT_STYLES[arg0]="fg=$one_dark_green"
ZSH_HIGHLIGHT_STYLES[autodirectory]="fg=$one_dark_blue,italic"

# Syntax: keywords, separators, redirections
ZSH_HIGHLIGHT_STYLES[reserved-word]="fg=$one_dark_purple"
ZSH_HIGHLIGHT_STYLES[commandseparator]="fg=$one_dark_purple"
ZSH_HIGHLIGHT_STYLES[redirection]="fg=$one_dark_purple"
ZSH_HIGHLIGHT_STYLES[named-fd]="fg=$one_dark_purple"
ZSH_HIGHLIGHT_STYLES[numeric-fd]="fg=$one_dark_purple"
ZSH_HIGHLIGHT_STYLES[assign]="fg=$one_dark_fg"

# Paths underline only when they resolve, so a typo'd path is visible
ZSH_HIGHLIGHT_STYLES[path]="fg=$one_dark_cyan,underline"
ZSH_HIGHLIGHT_STYLES[path_prefix]="fg=$one_dark_cyan"
ZSH_HIGHLIGHT_STYLES[path_pathseparator]="fg=$one_dark_cyan"
ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]="fg=$one_dark_cyan"

# Strings and substitutions
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]="fg=$one_dark_yellow"
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]="fg=$one_dark_yellow"
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]="fg=$one_dark_yellow"
ZSH_HIGHLIGHT_STYLES[rc-quote]="fg=$one_dark_yellow"
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]="fg=$one_dark_fg"
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]="fg=$one_dark_purple"
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]="fg=$one_dark_cyan"
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]="fg=$one_dark_cyan"
ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]="fg=$one_dark_cyan"
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]="fg=$one_dark_purple"
ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]="fg=$one_dark_purple"

# Flags, globs, comments
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]="fg=$one_dark_orange"
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]="fg=$one_dark_orange"
ZSH_HIGHLIGHT_STYLES[globbing]="fg=$one_dark_blue"
ZSH_HIGHLIGHT_STYLES[history-expansion]="fg=$one_dark_blue"
ZSH_HIGHLIGHT_STYLES[comment]="fg=$one_dark_grey,italic"
ZSH_HIGHLIGHT_STYLES[default]="fg=$one_dark_fg"

# Ghost text from zsh-autosuggestions, and the substring search hit/miss
# (its not-found default is a full red background, which is worse than the red text)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=$one_dark_grey"
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND="fg=$one_dark_green,bold"
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND="fg=$one_dark_red"
bindkey '^B' backward-word
bindkey '^F' forward-word
bindkey '^D' delete-word
bindkey '^E' end-of-line
bindkey '^A' beginning-of-line
# herdr-app sends cmd+f as CSI u for nvim; ignore it at the prompt
zle -N noop true
bindkey '^[[102;9u' noop

# android
export ANDROID_SDK_ROOT=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_SDK_ROOT/emulator
export PATH=$PATH:$ANDROID_SDK_ROOT/platform-tools

# Commandline Path is determined by version "/cmdline-tools/[VERSION]/bin" latest is the default from Android studio but please check you setup within the SDK Manager
export PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin

# Telemetry
export NEXT_TELEMETRY_DISABLED=1
export GH_TELEMETRY=false
export DO_NOT_TRACK=true

# Brew paths
export JAVA_HOME="/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"
export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"
export PATH=/opt/homebrew/share/google-cloud-sdk/bin:"$PATH"

alias chat="$dotfiles/bin/chat"
alias rename="$dotfiles/bin/renametab"
alias worktree-rm="$dotfiles/bin/worktree-rm"
alias worktree-prune="$dotfiles/bin/worktree-prune"
worktree-init() {
  local container_name
  if [[ $# -ge 2 ]]; then
    container_name="$2"
  else
    container_name="$(basename "$1" .git)"
  fi
  "$dotfiles/bin/worktree-init" "$@" && cd "$container_name"
}

# worktree-add function that changes to the new directory after creation
worktree-add() {
  local output=$("$dotfiles/bin/worktree-add" "$@")
  echo "$output"
  local worktree_path=$(echo "$output" | grep "^WORKTREE_PATH=" | cut -d= -f2)
  if [[ -n "$worktree_path" && -d "$worktree_path" ]]; then
    cd "$worktree_path"
  fi
}

fpath=($dotfiles/bin $fpath)

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

if command -v direnv >/dev/null 2>&1; then eval "$(direnv hook zsh)"; fi

# Copilot CLI under $WORK_DIR uses the work account even if direnv hasn't loaded
copilot() { "$HOME/dotfiles/bin/copilot" "$@"; }

# open: web links go to the folder's Firefox profile (FIREFOX_PROFILE), for Claude Code and Copilot too
export PATH="$HOME/dotfiles/bin/shims:$PATH"
