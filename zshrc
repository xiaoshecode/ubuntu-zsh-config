export PATH="$HOME/.local/bin:$PATH"

HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

PROMPT='%n@%m %1~ %# '

# 1. 增强 Tab 补全（需放在 compinit 之前）
for completion_dir in \
  "$HOME/.local/share/zsh/plugins/zsh-completions/src" \
  "/usr/share/zsh/vendor-completions" \
  "/opt/homebrew/share/zsh-completions" \
  "/usr/local/share/zsh-completions"
do
  [[ -d "$completion_dir" ]] && fpath=("$completion_dir" $fpath)
done
autoload -Uz compinit
compinit

# 2. 历史命令灰色提示（按 → 采纳）
for autosuggestions_file in \
  "/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
  "$HOME/.local/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" \
  "/opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
  "/usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
do
  if [[ -r "$autosuggestions_file" ]]; then
    source "$autosuggestions_file"
    break
  fi
done

# 3. fzf 模糊搜索（Ctrl+R 搜历史，Ctrl+T 搜文件）
if command -v fzf >/dev/null 2>&1; then
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  else
    [[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh
    [[ -r /usr/share/doc/fzf/examples/completion.zsh ]] && source /usr/share/doc/fzf/examples/completion.zsh
    [[ -r "$HOME/.fzf/shell/key-bindings.zsh" ]] && source "$HOME/.fzf/shell/key-bindings.zsh"
    [[ -r "$HOME/.fzf/shell/completion.zsh" ]] && source "$HOME/.fzf/shell/completion.zsh"
  fi
fi

# 4. zoxide 智能跳转（使用 z 命令跳转目录）
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# 5. 命令语法高亮（建议放在 .zshrc 最后）
for highlighting_file in \
  "/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
  "$HOME/.local/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
  "/opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
  "/usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
do
  if [[ -r "$highlighting_file" ]]; then
    source "$highlighting_file"
    break
  fi
done
