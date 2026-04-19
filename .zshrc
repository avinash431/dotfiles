eval "$(/opt/homebrew/bin/brew shellenv)"
eval "$(gh copilot alias -- zsh)"

. "$HOME/.langflow/uv/env"

# Added by Antigravity
export PATH="/Users/avinash/.antigravity/antigravity/bin:$PATH"

# bun completions
[ -s "/Users/avinash/.bun/_bun" ] && source "/Users/avinash/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="/opt/homebrew/opt/postgresql@15/bin:$PATH"

export OLLAMA_ORIGINS=chrome-extension://*,moz-extension://*,safari-web-extension://* ollama serve
export N8N_SECURE_COOKIE=false
# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/avinash/.lmstudio/bin"
# End of LM Studio CLI section


alias claude-mem='bun "/Users/avinash/.claude/plugins/cache/thedotmack/claude-mem/10.5.2/scripts/worker-service.cjs"'
eval "$(starship init zsh)"
alias python=python3
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
