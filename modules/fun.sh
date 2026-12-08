#!/usr/bin/env bash
# aero-station · modulo fun - futilidades anos 2000. resiliente: coleta falhas.
set -u

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0

echo "==> Pacotes oficiais (fun.txt)"
while read -r p; do
  case "$p" in ''|\#*) continue;; esac
  sudo pacman -S --needed --noconfirm "$p" || { echo "   !! pacman: $p"; FAIL=$((FAIL+1)); }
done < "$REPO_DIR/packages/fun.txt"

echo "==> AUR"
for p in pipes.sh asciiquarium spacecadetpinball-git; do
  yay -S --needed --noconfirm "$p" || { echo "   !! yay: $p"; FAIL=$((FAIL+1)); }
done

echo ""
echo "coisas pra abrir quando quiser sorriso gratis:"
echo "  cmatrix · pipes.sh · asciiquarium · tty-clock · peaclock"
echo "  cava · cool-retro-term · audacious (aceita skin winamp .wsz)"
echo "  SpaceCadetPinball · kmines · aisleriot · fastfetch"

exit $((FAIL > 0 ? 1 : 0))
