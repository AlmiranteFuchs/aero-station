#!/usr/bin/env bash
# aero-station · first-run.sh - checklist do primeiro boot no XPS 9310
# nao instala nada, so verifica e aponta o que falta.
set -u

c() { printf '\033[%sm%s\033[0m\n' "$1" "$2"; }
ok()   { c "32" "  ✓ $*"; }
warn() { c "33" "  ⚠ $*"; }
bad()  { c "31" "  ✗ $*"; }
hdr()  { c "36" ""; echo "== $*"; }

echo "aero-station · first-run checklist"
echo "----------------------------------------"

hdr "hardware"
MEM=$(awk '/MemTotal/ {printf "%.0f", $2/1048576}' /proc/meminfo)
if [ "$MEM" -ge 15 ]; then ok "RAM: ${MEM}GB (confortavel pra Unity/REAPER)"
elif [ "$MEM" -ge 7 ]; then warn "RAM: ${MEM}GB — funciona, mas evita 30 abas + engine juntos"
else bad "RAM: ${MEM}GB — apertado, considera zram"; fi

SSD=$(df -h / | awk 'NR==2{print $4}')
ok "disco livre em /: $SSD"
upower -i /org/freedesktop/UPower/devices/battery_BAT0 2>/dev/null | \
  awk '/capacity/ {print "  bateria health: "$2}' || true
lscpu | awk -F: '/Model name/ {gsub(/^ +/,"",$2); print "  cpu: "$2}'

hdr "servicos"
for s in NetworkManager sddm tlp thermald bluetooth; do
  if systemctl is-enabled "$s" >/dev/null 2>&1; then ok "$s ativo"; else warn "$s nao habilitado"; fi
done

hdr "desktop"
[ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && ok "hyprland rodando" || warn "hyprland nao detectado (rode dentro da sessao)"
command -v eww >/dev/null && eww ping 2>/dev/null | grep -q pong && ok "eww daemon ok" || warn "eww daemon nao respondeu — ~/.config/eww/scripts/start.sh"
pgrep -x hyprpaper >/dev/null && ok "hyprpaper ok" || warn "hyprpaper parado"

hdr "pendencias conhecidas"
if grep -q "YOUR_API_KEY\|api_key_here\|APIKEY" "$HOME/.config/eww/scripts/weather.sh" 2>/dev/null; then
  warn "weather widget sem API key → openweathermap.org, edita ~/.config/eww/scripts/weather.sh"
else
  ok "weather key aparentemente configurada"
fi

if fprintd-list "$USER" 2>/dev/null | grep -q "Fingerprints"; then
  ok "digital cadastrada"
else
  warn "sem digital: fprintd-enroll -f right-index-finger"
fi

git config --global user.email >/dev/null 2>&1 && ok "git configurado" || \
  warn "git sem identidade: git config --global user.name/email"

ls "$HOME/Pictures/Screenshots" >/dev/null 2>&1 || mkdir -p "$HOME/Pictures/Screenshots"

hdr "updates de firmware"
fwupdmgr get-updates 2>/dev/null | grep -q "No updatable" && ok "firmware em dia" || \
  warn "roda: sudo fwupdmgr update"

echo "----------------------------------------"
echo "modulos opcionais: ./install.sh --dev · ./install.sh --fun"
