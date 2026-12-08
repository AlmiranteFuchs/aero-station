#!/usr/bin/env bash
# aero-station · modulo shell - zsh padrao + zshrc linkado
set -u

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0
try() { echo "==> $1"; shift; "$@" || { echo "   !! falhou"; FAIL=$((FAIL+1)); }; }

try "zsh + plugins" sudo pacman -S --needed --noconfirm zsh zsh-autosuggestions zsh-syntax-highlighting

echo "==> linkando ~/.zshrc"
if [ -e "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
  mv "$HOME/.zshrc" "$HOME/.zshrc.bak.$(date +%s)"
  echo "   backup do .zshrc antigo"
fi
ln -sfn "$REPO_DIR/config/zsh/.zshrc" "$HOME/.zshrc" || FAIL=$((FAIL+1))

if [ "$SHELL" != "$(command -v zsh)" ]; then
  try "shell padrao -> zsh" sudo chsh -s "$(command -v zsh)" "$USER"
  echo "    (vale depois do logout/login)"
fi

# waterfox como browser padrao (instalado via AUR)
xdg-settings set default-web-browser waterfox.desktop 2>/dev/null || \
  xdg-settings set default-web-browser waterfox-browser.desktop 2>/dev/null || \
  echo "   !! default browser: confere o .desktop name com 'ls /usr/share/applications | grep -i water'"

exit $((FAIL > 0 ? 1 : 0))
