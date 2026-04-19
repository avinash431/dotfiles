# dotfiles

Personal macOS development environment for Claude Code workflows.

---

## Prerequisites

Install Homebrew first if not already installed:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Install core dependencies:

```bash
brew install git jq node fzf
```

---

## 1. iTerm2

Download and install from https://iterm2.com or:

```bash
brew install --cask iterm2
```

### Font

Install JetBrains Mono Nerd Font for starship icons and powerline segments:

```bash
brew install --cask font-jetbrains-mono-nerd-font
```

Then in iTerm2: **Settings → Profiles → Text → Font** → set to `JetBrainsMono Nerd Font`, size 13.

### Terminal Type

In iTerm2: **Settings → Profiles → Terminal → Report Terminal Type** → set to `xterm-256color`.

### Color Theme (Tokyo Night)

```bash
curl -L -o ~/Downloads/tokyo-night.itermcolors "https://raw.githubusercontent.com/folke/tokyonight.nvim/main/extras/iterm/tokyonight_night.itermcolors"
```

Then in iTerm2: **Settings → Profiles → Colors → Color Presets → Import** → select the downloaded file → apply.

---

## 2. Zsh Setup

### oh-my-zsh (optional but recommended)

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

### Autosuggestions and Syntax Highlighting

```bash
brew install zsh-autosuggestions zsh-syntax-highlighting
```

Add to `~/.zshrc`:

```bash
echo 'source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh' >> ~/.zshrc
echo 'source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh' >> ~/.zshrc
```

### fzf — Fuzzy Finder

Replaces linear command history search with an interactive fuzzy search interface.

```bash
brew install fzf
$(brew --prefix)/opt/fzf/install
```

Say `y` to all three prompts (auto-completion, key bindings, update shell configuration).

```bash
source ~/.zshrc
```

| Shortcut | Action |
|----------|--------|
| `Ctrl+R` | Fuzzy search command history |
| `Ctrl+T` | Fuzzy search files in current directory, paste path to prompt |
| `Alt+C` | Fuzzy search directories and cd into selected |

Usage: press `Ctrl+R`, start typing any part of a previous command, press `Enter` to execute or `Ctrl+C` to cancel.

### Starship Prompt

```bash
brew install starship
echo 'eval "$(starship init zsh)"' >> ~/.zshrc
```

Apply tokyo-night preset:

```bash
starship preset tokyo-night -o ~/.config/starship.toml
source ~/.zshrc
```

Copy starship config from this repo:

```bash
cp .config/starship.toml ~/.config/starship.toml
```

---

## 3. tmux

### Install

```bash
brew install tmux
```

### Config

Copy tmux config from this repo:

```bash
cp .tmux.conf ~/.tmux.conf
```

### Plugin Manager (tpm)

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

### Install Plugins

Start a tmux session then press `Ctrl+B then I` (capital I) to install plugins:

```bash
tmux new -s main
# Inside tmux: Ctrl+B then I
```

Plugins installed:
- `tmux-resurrect` — save and restore sessions
- `tmux-continuum` — auto-save every 15 minutes

### Key Bindings

| Action | Keys |
|--------|------|
| Prefix | `Ctrl+B` |
| Vertical split | `Ctrl+B then \|` |
| Horizontal split | `Ctrl+B then -` |
| Switch panes | `Alt+arrow keys` |
| Resize panes | `Ctrl+B then arrow keys` |
| Detach session | `Ctrl+B then d` |
| Save layout | `Ctrl+B then Ctrl+S` |
| Restore layout | `Ctrl+B then Ctrl+R` |
| Mouse scroll | Enabled by default |

### Recommended Session Layout

```
tmux new -s ocr-eval    # project work
tmux new -s personal    # personal projects
tmux new -s infra       # infrastructure/devops
```

3-pane layout per session:

```
┌─────────────────────┬──────────────┐
│                     │  Logs/Watch  │
│    Claude Code      ├──────────────┤
│                     │     Git      │
└─────────────────────┴──────────────┘
```

---

## 4. Claude Code

### Install

```bash
npm install -g @anthropic-ai/claude-code
```

### Settings

Copy settings from this repo:

```bash
mkdir -p ~/.claude
cp .claude/settings.json ~/.claude/settings.json
```

Update `settings.json` with your username in the hook paths if needed.

### Statusline

The statusline shows model, git branch, token usage, context %, cost, lines changed, and rate limits — tuned for Pro plan.

```bash
cp .claude/statusline.sh ~/.claude/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Test it:

```bash
echo '{"model":{"display_name":"Claude Sonnet 4.6"},"workspace":{"current_dir":"/tmp"},"context_window":{"total_input_tokens":12000,"total_output_tokens":3000,"used_percentage":45},"cost":{"total_cost_usd":0.0084,"total_lines_added":42,"total_lines_removed":7},"rate_limits":{"five_hour":{"used_percentage":38,"resets_at":'"$(( $(date +%s) + 7200 ))"'},"seven_day":{"used_percentage":22,"resets_at":'"$(( $(date +%s) + 345600 ))"'}}}' | ~/.claude/statusline.sh
```

Sample output:

```
Claude Sonnet 4.6 [Pro] | ⎇ main | in:12k out:3k | ctx 45% | $0.0084 | +42/-7 | 5h 38% ⏱ 1h59m | 7d 22% ⏱ 3d23h
```

### Sound Notification Hooks

Two hooks for audio notifications — no visual popups, just `afplay` system sounds:

| Event | Sound | Trigger |
|-------|-------|---------|
| Task complete | Hero | Claude finishes responding |
| Permission needed | Glass | Claude needs approval |
| Awaiting input | Ping | Claude waiting for next message |

```bash
mkdir -p ~/.claude/hooks
cp .claude/hooks/notify-stop.sh ~/.claude/hooks/notify-stop.sh
cp .claude/hooks/notify-permission.sh ~/.claude/hooks/notify-permission.sh
chmod +x ~/.claude/hooks/notify-stop.sh ~/.claude/hooks/notify-permission.sh
```

Test sounds manually:

```bash
afplay /System/Library/Sounds/Hero.aiff    # task complete
afplay /System/Library/Sounds/Glass.aiff   # permission needed
afplay /System/Library/Sounds/Ping.aiff    # awaiting input
```

### Plugins

Add marketplaces:

```bash
# Inside Claude Code
/plugin marketplace add anthropics/claude-code
/plugin marketplace add anthropics/claude-plugins-official
/plugin marketplace add glittercowboy/taches-cc-resources
/plugin marketplace add thedotmack/claude-mem
/plugin marketplace add JuliusBrussee/caveman
```

Install plugins:

```bash
/plugin install code-review@claude-code-plugins
/plugin install pr-review-toolkit@claude-code-plugins
/plugin install feature-dev@claude-code-plugins
/plugin install commit-commands@claude-code-plugins
/plugin install context7@claude-plugins-official
/plugin install pyright-lsp@claude-plugins-official
/plugin install taches-cc-resources@taches-cc-resources
/plugin install claude-mem@thedotmack
/plugin install caveman@caveman
```

Then reload:

```bash
/reload-plugins
```

Expected output: `9 plugins · 35 skills · 18 agents · 10 hooks · 2 plugin MCP servers · 1 plugin LSP server`

### Plugin Quick Reference

| Plugin | When to use |
|--------|-------------|
| `/caveman` | Coding sessions — reduces output tokens ~65% |
| `"normal mode"` | Before writing docs, whitepapers, RFP responses |
| `/code-review` | After any meaningful code change before pushing |
| `/pr-review-toolkit:review-pr` | Deep review before whitepaper freeze |
| `/feature-dev` | Adding new features requiring architecture thinking |
| `/commit-commands:commit` | Replaces manual git add + commit |
| `context7` | Auto-invoked when working with external SDKs |
| `/create-plans` | Starting a new work sprint or feature |
| `/ask-me-questions` | Before starting a large ambiguous task |
| `/debug-like-expert` | Complex bugs where standard debugging fails |

### claude-mem

Persistent memory across sessions. Verify it's running:

```bash
curl http://localhost:37777/api/observations 2>/dev/null | head -c 200
```

Web viewer: http://localhost:37777

---

## 5. File Structure

```
dotfiles/
├── README.md
├── .tmux.conf
├── .zshrc
├── .config/
│   └── starship.toml
└── .claude/
    ├── settings.json
    ├── statusline.sh
    └── hooks/
        ├── notify-stop.sh
        └── notify-permission.sh
```

---

## 6. Fresh Machine Checklist

- [ ] Install Homebrew
- [ ] Install iTerm2
- [ ] Install JetBrains Mono Nerd Font
- [ ] Set font in iTerm2
- [ ] Set terminal type to xterm-256color
- [ ] Import tokyo-night color theme
- [ ] Install zsh-autosuggestions + zsh-syntax-highlighting
- [ ] Install fzf and run key bindings setup
- [ ] Install starship and apply tokyo-night preset
- [ ] Install tmux
- [ ] Clone tpm
- [ ] Copy .tmux.conf
- [ ] Install tmux plugins with Ctrl+B I
- [ ] Install Claude Code
- [ ] Copy .claude/settings.json
- [ ] Copy and chmod statusline.sh
- [ ] Copy and chmod hook scripts
- [ ] Add plugin marketplaces in Claude Code
- [ ] Install all plugins
- [ ] Reload plugins and verify counts
- [ ] Verify claude-mem worker at localhost:37777
- [ ] Test sound notifications with afplay
- [ ] Test statusline with mock input
- [ ] Create tmux sessions and save layout
