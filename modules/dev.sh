#!/usr/bin/env bash
# aero-station · modulo dev - gamedev + musica. resiliente: coleta falhas.
set -u

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0
try() { echo "==> $1"; shift; "$@" || { echo "   !! falhou"; FAIL=$((FAIL+1)); }; }

echo "==> Pacotes oficiais (dev.txt)"
while read -r p; do
  case "$p" in ''|\#*) continue;; esac
  sudo pacman -S --needed --noconfirm "$p" || { echo "   !! pacman: $p"; FAIL=$((FAIL+1)); }
done < "$REPO_DIR/packages/dev.txt"

echo "==> AUR (reaper, aseprite, sintetizadores)"
for p in reaper aseprite surge-xt; do
  yay -S --needed --noconfirm "$p" || { echo "   !! yay: $p"; FAIL=$((FAIL+1)); }
done

try "grupo docker" sudo usermod -aG docker "$USER"
try "docker service" sudo systemctl enable --now docker

echo "Pronto. Godot/Reaper/Aseprite por ai."
exit $((FAIL > 0 ? 1 : 0))
