#!/usr/bin/env bash
# aero-station · modulo sddm - login vidro fosco estilo frutiger aero
# sugar-candy + wallpaper aero + blur total. resiliente: falhas isoladas.
set -u

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0
try() { echo "==> $1"; shift; "$@" || { echo "   !! falhou"; FAIL=$((FAIL+1)); }; }

try "sddm (pacman)" sudo pacman -S --needed --noconfirm sddm
try "sugar-candy (AUR)" yay -S --needed --noconfirm sddm-sugar-candy-git

if [ -d /usr/share/sddm/themes/sugar-candy ]; then
  echo "==> wallpaper de fundo"
  sudo mkdir -p /usr/share/sddm/themes/sugar-candy/Backgrounds
  sudo cp "$REPO_DIR/wallpapers/HIRAETH.png" \
          /usr/share/sddm/themes/sugar-candy/Backgrounds/aero.png || FAIL=$((FAIL+1))

  echo "==> theme.conf.user (vidro + blur total)"
  sudo tee /usr/share/sddm/themes/sugar-candy/theme.conf.user > /dev/null << 'CONF'
[General]
Background="Backgrounds/aero.png"
DimBackgroundImage="0.0"
ScaleImageCropped=true
ScreenWidth=1920
ScreenHeight=1200
FullBlur=true
PartialBlur=false
BlurRadius=60
HaveFormBackground=true
FormPosition=center
BackgroundColor="#dceef5"
AccentColor="#3a9bc4"
MainColor="#1a2b33"
OverrideTextFieldColor="#f5fbff"
ForceRightToLeft=false
DateFormat="dddd, d MMMM"
HeaderText="bem-vindo de volta :)"
CONF

  sudo mkdir -p /etc/sddm.conf.d
  sudo tee /etc/sddm.conf.d/aero.conf > /dev/null << 'CONF'
[Theme]
Current=sugar-candy
CONF

  try "ativando sddm" sudo systemctl enable sddm.service --force
  echo "Pronto. Reboot pra ver o login aero."
else
  echo "!! tema sugar-candy nao instalado, pulando configuracao"
  FAIL=$((FAIL+1))
fi

exit $((FAIL > 0 ? 1 : 0))
