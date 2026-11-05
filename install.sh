#!/usr/bin/env bash
set -euo pipefail

# Always run from the repo root (where this script lives)
cd "$(dirname "$0")"

ACTION="stow"
if [[ "${1:-}" == "--unstow" || "${1:-}" == "-D" ]]; then
    ACTION="unstow"
fi

echo "🔍 Detecting operating system..."
case "$(uname -s)" in
    Linux*)  OS="linux" ;;
    Darwin*) OS="macos" ;;
    *) echo "❌ Unsupported OS: $(uname -s)" && exit 1 ;;
esac
echo "✅ Detected OS: $OS"
echo

# Function to (un)stow each subfolder in a given directory
process_folder_by_folder() {
    local base_dir="$1"
    local action="$2"

    if [[ -d "$base_dir" ]]; then
        echo "📦 Processing '$base_dir' for action: $action"
        # Change into the base_dir so package names are relative
        pushd "$base_dir" > /dev/null || return
        # iterate only directories
        for pkg in */; do
            # skip if not a directory (safety) or if pattern doesn't match
            [[ -z "$pkg" ]] && continue
            pkg_name=$(basename "$pkg")
            # ignore hidden folders like .git, dotfiles metadata, etc.
            if [[ "$pkg_name" == .* ]]; then
                continue
            fi

            if [[ "$action" == "stow" ]]; then
                echo "  🔗 Stowing $pkg_name ..."
                stow --dotfiles -v -t ~ "$pkg_name" || echo "  ⚠️ Failed to stow $pkg_name"
            else
                echo "  🧹 Unstowing $pkg_name ..."
                stow -D --dotfiles -v -t ~ "$pkg_name" || echo "  ⚠️ Failed to unstow $pkg_name"
            fi
        done
        popd > /dev/null
        echo
    else
        echo "🚫 Skipping $base_dir (not found)"
    fi
}

# Run for both common and OS-specific directories
if [[ "$ACTION" == "stow" ]]; then
    echo "🔗 Stowing common configs folder-by-folder..."
    process_folder_by_folder "common" "stow"

    echo "🔗 Stowing $OS-specific configs folder-by-folder..."
    process_folder_by_folder "$OS" "stow"

    echo "✨ All done! Dotfiles for '$OS' have been stowed."
else
    echo "🧹 Unstowing common configs folder-by-folder..."
    process_folder_by_folder "common" "unstow"

    echo "🧹 Unstowing $OS-specific configs folder-by-folder..."
    process_folder_by_folder "$OS" "unstow"

    echo "✅ All dotfiles have been unstowed for '$OS'."
fi

###############################################################################
# Linux: configurar credenciais do GitHub via gh CLI
###############################################################################
# No Omarchy 4 o gh gerencia as credenciais do git para o GitHub.
# `gh auth setup-git` registra o credential helper no config global do git.
if [[ "$OS" == "linux" ]] && command -v gh >/dev/null; then
  if grep -q "gh auth git-credential" "$HOME/.gitconfig" 2>/dev/null; then
    echo "🔐 Credential helper do gh já configurado em ~/.gitconfig."
  elif gh auth status >/dev/null 2>&1; then
    echo "🔐 Configurando credential helper do git via gh..."
    gh auth setup-git
  else
    echo "⚠️  gh instalado mas não autenticado. Rode 'gh auth login' e depois 'gh auth setup-git'."
  fi
fi

###############################################################################
# Linux: garantir função wrapper 'y' do Yazi no ~/.bashrc
###############################################################################
if [[ "$OS" == "linux" && -f "$HOME/.bashrc" ]]; then
  if ! grep -q "yazi-cwd" "$HOME/.bashrc"; then
    echo "🦆 Adicionando função wrapper 'y' do Yazi ao ~/.bashrc..."
    cat << 'EOF' >> "$HOME/.bashrc"

# Yazi wrapper: muda para o diretório atual ao sair com 'q' ('Q' sai sem mudar)
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  command yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

function yazi() {
  if [[ "$*" == *"--"* ]]; then
    command yazi "$@"
  else
    y "$@"
  fi
}
EOF
  fi
fi

###############################################################################
# macOS: redirecionar a config do espanso para ~/.config/espanso
###############################################################################
# No macOS o espanso (v2) le por padrao ~/Library/Application Support/espanso,
# enquanto no Linux ele le ~/.config/espanso. Para manter uma unica fonte no
# dotfiles (common/espanso -> ~/.config/espanso), criamos um symlink no macOS
# apontando o caminho padrao da Library para ~/.config/espanso.
if [[ "$OS" == "macos" ]]; then
  ESPANSO_LINK_TARGET="$HOME/.config/espanso"
  ESPANSO_MAC_DIR="$HOME/Library/Application Support/espanso"

  if [[ -e "$ESPANSO_LINK_TARGET" || -L "$ESPANSO_LINK_TARGET" ]]; then
    if [[ -L "$ESPANSO_MAC_DIR" ]]; then
      echo "🔗 espanso: symlink do macOS já existe, nada a fazer."
    elif [[ -e "$ESPANSO_MAC_DIR" ]]; then
      echo "📦 espanso: backup de config existente -> ${ESPANSO_MAC_DIR}.bak"
      mv "$ESPANSO_MAC_DIR" "${ESPANSO_MAC_DIR}.bak"
      ln -s "$ESPANSO_LINK_TARGET" "$ESPANSO_MAC_DIR"
      echo "✅ espanso: symlink criado ($ESPANSO_MAC_DIR -> $ESPANSO_LINK_TARGET)"
    else
      ln -s "$ESPANSO_LINK_TARGET" "$ESPANSO_MAC_DIR"
      echo "✅ espanso: symlink criado ($ESPANSO_MAC_DIR -> $ESPANSO_LINK_TARGET)"
    fi
  else
    echo "⚠️ espanso: ~/.config/espanso não encontrado; rode o stow antes."
  fi
fi

###############################################################################
# Inicializar o Secret Service (keyring) na sessão do usuário
###############################################################################
# Necessário para que o libsecret consiga armazenar credenciais
# Deve rodar na sessão gráfica (Wayland/X11)
if command -v gnome-keyring-daemon >/dev/null; then
  eval "$(gnome-keyring-daemon --start --components=secrets,ssh)"
  export SSH_AUTH_SOCK
fi
