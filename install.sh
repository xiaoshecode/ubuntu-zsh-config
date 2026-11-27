#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="${HOME}/.local/share/zsh/plugins"
LOCAL_BIN="${HOME}/.local/bin"
USE_SSH=0
SKIP_CHSH=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [--ssh] [--no-chsh]

Options:
  --ssh       Clone fallback GitHub plugins over SSH instead of HTTPS
  --no-chsh   Do not change the default login shell to zsh
  -h, --help  Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ssh) USE_SSH=1 ;;
    --no-chsh) SKIP_CHSH=1 ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

run_sudo() {
  if [[ "$(id -u)" -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    return 1
  fi
}

can_use_apt() {
  command -v apt-get >/dev/null 2>&1 && {
    [[ "$(id -u)" -eq 0 ]] || command -v sudo >/dev/null 2>&1
  }
}

clone_plugin() {
  local repo="$1"
  local target="$2"
  local url="https://github.com/${repo}.git"

  if [[ "$USE_SSH" -eq 1 ]]; then
    url="git@github.com:${repo}.git"
  fi

  if [[ -d "$target/.git" ]]; then
    git -C "$target" pull --ff-only
  elif [[ ! -d "$target" ]]; then
    mkdir -p "$(dirname "$target")"
    git clone --depth=1 "$url" "$target"
  fi
}

install_apt_packages() {
  local packages=(zsh git curl fzf zsh-autosuggestions zsh-syntax-highlighting)

  run_sudo apt-get update
  run_sudo apt-get install -y "${packages[@]}"

  if apt-cache show zoxide >/dev/null 2>&1; then
    run_sudo apt-get install -y zoxide
  fi
}

ensure_zsh_completions() {
  if command -v git >/dev/null 2>&1; then
    clone_plugin "zsh-users/zsh-completions" "${PLUGIN_DIR}/zsh-completions"
  else
    echo "Warning: git not found, skipped zsh-completions." >&2
  fi
}

ensure_fallback_plugins() {
  if [[ ! -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    clone_plugin "zsh-users/zsh-autosuggestions" "${PLUGIN_DIR}/zsh-autosuggestions"
  fi

  if [[ ! -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    clone_plugin "zsh-users/zsh-syntax-highlighting" "${PLUGIN_DIR}/zsh-syntax-highlighting"
  fi
}

ensure_fzf() {
  if command -v fzf >/dev/null 2>&1 || [[ -x "${LOCAL_BIN}/fzf" ]]; then
    return
  fi

  if command -v git >/dev/null 2>&1; then
    clone_plugin "junegunn/fzf" "${HOME}/.fzf"
    "${HOME}/.fzf/install" --bin --no-update-rc
    ln -sf "${HOME}/.fzf/bin/fzf" "${LOCAL_BIN}/fzf"
  else
    echo "Warning: git not found, skipped fzf installation." >&2
  fi
}

ensure_zoxide() {
  if command -v zoxide >/dev/null 2>&1 || [[ -x "${LOCAL_BIN}/zoxide" ]]; then
    return
  fi

  if command -v curl >/dev/null 2>&1; then
    mkdir -p "${LOCAL_BIN}"
    curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
  else
    echo "Warning: curl not found, skipped zoxide installation." >&2
  fi
}

install_zshrc() {
  local target="${HOME}/.zshrc"
  local source_file="${SCRIPT_DIR}/zshrc"

  if [[ -e "$target" || -L "$target" ]]; then
    if cmp -s "$source_file" "$target"; then
      echo "~/.zshrc is already up to date."
      return
    fi

    local backup="${HOME}/.zshrc.bak.$(date +%Y%m%d_%H%M%S)"
    cp -L "$target" "$backup"
    echo "Backed up existing ~/.zshrc to ${backup}"
  fi

  cp "$source_file" "$target"
  echo "Installed ${target}"
}

maybe_change_shell() {
  [[ "$SKIP_CHSH" -eq 1 ]] && return

  local zsh_path
  zsh_path="$(command -v zsh || true)"
  [[ -n "$zsh_path" ]] || return

  if [[ "${SHELL:-}" == "$zsh_path" ]]; then
    return
  fi

  if command -v chsh >/dev/null 2>&1; then
    echo "Changing default shell to ${zsh_path}..."
    chsh -s "$zsh_path" || echo "Warning: chsh failed. Run 'chsh -s ${zsh_path}' manually." >&2
  fi
}

main() {
  mkdir -p "${LOCAL_BIN}"

  if can_use_apt; then
    install_apt_packages
  else
    echo "Notice: apt-get/sudo unavailable, skipping system package installation."
  fi

  ensure_zsh_completions
  ensure_fallback_plugins
  ensure_fzf
  ensure_zoxide
  install_zshrc
  maybe_change_shell

  echo "Done. Run 'exec zsh' to start using the new configuration."
}

main
