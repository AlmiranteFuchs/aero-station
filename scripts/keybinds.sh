#!/usr/bin/env bash
# aero-station · keybinds.sh - cheatsheet dos atalhos via wofi
wofi --dmenu -p "keybinds" --width 520 --lines 22 << 'EOF' > /dev/null
SUPER + Enter          kitty
SUPER + D              launcher (wofi)
SUPER + E              arquivos (caja)
SUPER + Q              fechar janela
SUPER + F              fullscreen
SUPER + SHIFT + SPACE  janela flutuante
SUPER + L              lock (hyprlock)
SUPER + ESC            menu de energia (wlogout)
SUPER + /              este cheatsheet
SUPER + 1..0           ir pro workspace N
SUPER + SHIFT + 1..0   mover janela pro workspace N
SUPER + SHIFT + S      screenshot de regiao
PRINT                  screenshot da tela toda
SUPER + SHIFT + V      historico do clipboard
SUPER + SHIFT + R      gravar regiao da tela
SUPER + arrastar LMB   mover janela
SUPER + arrastar RMB   redimensionar janela
swipe 3 dedos          trocar workspace
teclas fn              volume / brilho / play-pause
EOF
