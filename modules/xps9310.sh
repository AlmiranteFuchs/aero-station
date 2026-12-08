#!/usr/bin/env bash
# aero-station · modulo xps9310 - energia, digital e firmware do Dell XPS 9310
# resiliente: cada etapa falha isolada, resumo no fim; sai !=0 se algo falhou.
set -u

FAIL=0
try() { echo "==> $1"; shift; "$@" || { echo "   !! falhou"; FAIL=$((FAIL+1)); }; }

try "Energia: tlp"        sudo systemctl enable --now tlp.service
try "Energia: thermald"   sudo systemctl enable --now thermald.service
# conflito com power-profiles-daemon se veio junto
sudo systemctl disable --now power-profiles-daemon.service 2>/dev/null || true

try "Firmware Dell (fwupd refresh)" sudo fwupdmgr refresh --force
sudo fwupdmgr get-updates || true
echo "    se aparecer update: sudo fwupdmgr update"

echo "==> Digital (fprintd)"
echo "    cadastrar:  fprintd-enroll -f right-index-finger $USER"
echo "    usar no sudo: edita /etc/pam.d/sudo incluindo pam_fprintd.so"

echo "==> Intel graphics: i915 + Iris Xe nativo; VAAPI via intel-media-driver (ja no base.txt)"
echo "    gestos do touchpad vem ligados no hyprland.conf (swipe 3 dedos = workspace)"

exit $((FAIL > 0 ? 1 : 0))
