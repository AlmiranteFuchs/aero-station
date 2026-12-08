#!/usr/bin/env bash
# aero-station · install.sh
# plug-and-play da workstation no Dell XPS 9310 (EndeavourOS / Arch + yay).
#
# design: tarefas rodam em paralelo onde da (pacman tem lock, entao pacotes
# sao uma chain sequencial; dotfiles/temas/wallpapers rodam em paralelo).
# nada aborta o processo: cada tarefa loga em logs/<nome>.log e o resumo
# final mostra o que falhou pra voce rerodar so aquilo.
#
# uso:
#   ./install.sh            # tudo (pkgs + dots + temas + sddm + hardware)
#   ./install.sh --dots     # so dotfiles/temas/wallpapers (sem pkgs)
#   ./install.sh --dev      # + stack de gamedev/musica
#   ./install.sh --fun      # + futilidades anos 2000
#   ./install.sh --no-sddm  # pula o login manager
#   ./install.sh --no-hw    # pula tweaks do xps 9310

set -u
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOGS="$REPO_DIR/logs"
mkdir -p "$LOGS"
: > "$LOGS/status"

DO_DOTS=1; DO_PKGS=1; DO_DEV=0; DO_FUN=0; DO_SDDM=1; DO_HW=1
for arg in "$@"; do
  case "$arg" in
    --dots)     DO_PKGS=0; DO_SDDM=0; DO_HW=0 ;;
    --dev)      DO_DEV=1 ;;
    --fun)      DO_FUN=1 ;;
    --all)      DO_DEV=1; DO_FUN=1 ;;
    --no-sddm)  DO_SDDM=0 ;;
    --no-hw)    DO_HW=0 ;;
    *) echo "flag desconhecida: $arg"; exit 2 ;;
  esac
done

c()    { printf '\033[%sm%s\033[0m\n' "$1" "$2"; }
info() { c "36" "==> $*"; }
warn() { c "33" "   !! $*"; }

# roda cmd em background: output aparece ao vivo prefixado com [nome]
# e tambem grava em logs/<nome>.log; nunca mata o script
run() {
  local name=$1; shift
  { "$@" 2>&1 | tee "$LOGS/$name.log" | sed "s/^/[$name] /"
    echo "$name ${PIPESTATUS[0]}" >>"$LOGS/status"; } &
  echo "   ↳ $name (pid $!)"
}

# instala lista de pacotes; se o batch falhar, vai um a um coletando falhas
install_list() { # <pacman|yay> <arquivo>
  local pm=$1 file=$2 pkgs p
  mapfile -t pkgs < <(grep -vE '^\s*(#|$)' "$file" | grep -vE '^# AUR')
  ((${#pkgs[@]})) || return 0
  if ! $pm -S --needed --noconfirm "${pkgs[@]}"; then
    warn "batch falhou ($file), tentando pacote a pacote"
    for p in "${pkgs[@]}"; do
      $pm -S --needed --noconfirm "$p" || warn "falhou: $p"
    done
  fi
}

ensure_yay() {
  command -v yay >/dev/null && return 0
  info "yay nao encontrado, compilando do AUR"
  sudo pacman -S --needed --noconfirm git base-devel || return 1
  local tmp; tmp=$(mktemp -d)
  git clone --depth 1 https://aur.archlinux.org/yay.git "$tmp/yay" || return 1
  (cd "$tmp/yay" && makepkg -si --noconfirm)
}

# ---------- tarefas ----------

task_pkgs() { install_list "sudo pacman" "$REPO_DIR/packages/base.txt"; }
task_aur()  { ensure_yay && install_list yay "$REPO_DIR/packages/aur.txt"; }
task_dev()  { bash "$REPO_DIR/modules/dev.sh"; }
task_fun()  { bash "$REPO_DIR/modules/fun.sh"; }
task_sddm() { bash "$REPO_DIR/modules/sddm.sh"; }
task_hw()   { bash "$REPO_DIR/modules/xps9310.sh"; }
task_shell() { bash "$REPO_DIR/modules/shell.sh"; }

task_dots() {
  mkdir -p "$HOME/.config"
  for d in "$REPO_DIR/config"/*/; do
    local name; name=$(basename "$d")
    local target="$HOME/.config/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      mv "$target" "$target.bak.$(date +%s)" && warn "backup: $target"
    fi
    ln -sfn "$d" "$target" || warn "falhou link $name"
  done
  chmod +x "$REPO_DIR"/config/eww/scripts/*.sh "$REPO_DIR"/config/kitty/splash.sh "$REPO_DIR"/scripts/*.sh 2>/dev/null || true
}

task_wallpapers() {
  mkdir -p "$HOME/Pictures/wallpapers" "$HOME/Pictures/Screenshots"
  cp -rn "$REPO_DIR/wallpapers/"* "$HOME/Pictures/wallpapers/" || true
}

task_themes() {
  mkdir -p "$HOME/.themes" "$HOME/.local/share/icons"
  cp -r "$REPO_DIR/themes/gtk/"* "$HOME/.themes/" || warn "gtk theme falhou"
  cp -r "$REPO_DIR/themes/icons/"* "$HOME/.local/share/icons/" || warn "icons falhou"
  gsettings set org.gnome.desktop.interface gtk-theme "diinki-aero" || true
  gsettings set org.gnome.desktop.interface icon-theme "crystal-remix-icon-theme-diinki-version" || true
  gsettings set org.gnome.desktop.interface color-scheme "prefer-light" || true
}

# ---------- execucao ----------

info "aero-station install — logs em $LOGS"

if [ "$DO_PKGS" = 1 ]; then
  # pacotes sao chain sequencial (pacman lock), rodam como 1 job
  # output ao vivo com tag [pkgs] ou [dev]/[fun], log separado em packages.log
  {
    tag=pkgs-base; task_pkgs 2>&1 | sed "s/^/[pkgs] /";  echo "$tag ${PIPESTATUS[0]}" >>"$LOGS/status"
    tag=pkgs-aur;  task_aur  2>&1 | sed "s/^/[aur] /";   echo "$tag ${PIPESTATUS[0]}" >>"$LOGS/status"
    [ "$DO_DEV" = 1 ] && { tag=dev; task_dev 2>&1 | sed "s/^/[dev] /"; echo "$tag ${PIPESTATUS[0]}" >>"$LOGS/status"; }
    [ "$DO_FUN" = 1 ] && { tag=fun; task_fun 2>&1 | sed "s/^/[fun] /"; echo "$tag ${PIPESTATUS[0]}" >>"$LOGS/status"; }
  } 2>&1 | tee "$LOGS/packages.log" &
  echo "   ↳ chain de pacotes (pid $!) — output ao vivo abaixo"
fi

if [ "$DO_DOTS" = 1 ]; then
  run dots task_dots
  run wallpapers task_wallpapers
  run themes task_themes
fi

# espera a chain de pacotes antes de sddm/hardware (precisam dos bins)
wait

if [ "$DO_PKGS" = 1 ]; then
  [ "$DO_SDDM" = 1 ] && run sddm task_sddm
  [ "$DO_HW" = 1 ]   && run hardware task_hw
  run shell task_shell
  wait
fi

# ---------- resumo ----------
echo
info "resumo:"
FAILED=0
while read -r name code; do
  if [ "$code" = 0 ]; then c "32" "  ✓ $name"; else c "31" "  ✗ $name → logs/$name.log"; FAILED=$((FAILED+1)); fi
done < "$LOGS/status"
[ -s "$LOGS/status" ] || echo "  (nada rodou)"

echo
if [ "$FAILED" = 0 ]; then c "32" "tudo certo. reboot pra entrar no hyprland aero :)"; else c "31" "$FAILED tarefa(s) falharam — ver logs/ e rerode"; fi
