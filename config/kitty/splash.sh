#!/bin/sh
# aero-station · splash de boot do kitty - carinha de POST de BIOS antiga

clear
printf '\033[36m'
cat << 'ART'

       o    .   °
    o     .          .
  ╭──────────────────╮
  │   aero-station   │   (c) 2003 vibes incorporated
  │    · y2k ·       │
  ╰──────────────────╯

ART
printf '\033[32m   kernel panic? nunca ouvi falar.\033[0m\n\n'
sleep 0.4
exec zsh -l
