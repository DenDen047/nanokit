# 🔧 Settings from /etc/zshrc (skipped via GLOBAL_RCS in .zshenv)
# UTF-8 combining characters support
if [[ ! -x /usr/bin/locale ]] || [[ "$(locale LC_CTYPE)" == "UTF-8" ]]; then
    setopt COMBINING_CHARS
fi

# 🔧 Initialize completion system
autoload -Uz compinit && compinit

# 📜 History
export HISTFILE="$HOME/.zsh_history"
export HISTSIZE=10000
export SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

# 🔣 Treat a leading "=" as a plain character. With EQUALS on, `echo =====`
# fails with "==== not found" and aborts the rest of the command line, which
# broke many Claude Code Bash calls (Claude Code copies these options at startup).
unsetopt EQUALS

# 👾 For shell tools like Claude
export PATH="$HOME/.local/bin:$PATH"
export PATH="/usr/local/bin:$PATH"
export PATH="$HOME/.bun/bin:$PATH"

# 🪄 Pixi
export PATH="$HOME/.pixi/bin:$PATH"
eval "$(pixi completion --shell zsh)"

# ⬢ fnm (Node version manager; the fnm binary itself is pixi-managed via pixi-global.toml)
# Must come after ~/.pixi/bin is on PATH so the `fnm` shim resolves.
# --use-on-cd auto-switches Node when entering a dir with .node-version / .nvmrc.
if command -v fnm &> /dev/null; then
    eval "$(fnm env --use-on-cd)"
fi

# 🎩 Zsh Plugin Manager
# 2>/dev/null: suppress starship's "failed to load module: zsh/mathfunc"
# (pixi zsh lacks this module; workaround defined below)
eval "$(sheldon source)" 2>/dev/null

# Workaround: pixi zsh lacks zsh/mathfunc module needed by starship
# Redefine starship's time function without int()/rint()
if ! zmodload -e zsh/mathfunc 2>/dev/null; then
    zmodload zsh/datetime 2>/dev/null
    __starship_get_time() {
        STARSHIP_CAPTURED_TIME=$(( ${EPOCHREALTIME} * 1000 ))
        STARSHIP_CAPTURED_TIME=${STARSHIP_CAPTURED_TIME%.*}
    }
fi

# λ lambda cloud command
lambda-cloud() {
  if [[ -n "$1" ]]; then
    sed -i '' 's/HostName .*/HostName '"$1"'/' ~/.ssh/config.d/lambda
    echo "Lambda IP → $1"
  fi
  # Open Remote SSH on Cursor
  cursor --remote ssh-remote+lambda /home/ubuntu/SyncHuman
}

# 🎨 ColorTheme (shared with nvim)
base16_gruvbox-dark-hard

# 🌀 zoxide
eval "$(zoxide init zsh)"

# 📁 root directory for ghq ($GHQ_ROOT/github.com/$owner/$repo)
export GHQ_ROOT="$HOME/ghq"
# 🌳 gwq
source <(gwq completion zsh)

# 📝 editor
export EDITOR="nvim"
alias vi="nvim"
alias vim="nvim"

# 🐱 cat
alias cat="bat -pp"

# 📝 eza
alias ls="lsd"
alias ll="lsd -l"

# 🤖 Claude Code
alias cc="claude --allow-dangerously-skip-permissions"

# 📦 direnv
eval "$(direnv hook zsh)"

# 🔌 codex / grok / agy: add the client's MCP servers in nested repositories (claude-settings)
[[ -r "$HOME/.config/claude-settings/agent-launch.zsh" ]] && source "$HOME/.config/claude-settings/agent-launch.zsh"

# 🥟 bun
alias bunx="bun x"

# 💬 discord webhook
export WEBHOOK_URL=

# comfy-env
# source "$HOME/.comfy-env-profile"

# ⏱️ ActivityWatch ターミナル・ウォッチャー (cwd/リポジトリを passive 記録)
source "$HOME/nanokit/zsh/aw-terminal-watcher.zsh"
