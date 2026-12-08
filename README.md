# aero-station

Workstation plug-and-play pro **Dell XPS 9310** rodando **EndeavourOS + Hyprland**, tema frutiger aero / y2k. Fork personalizado do [diinki-aero](https://github.com/diinki/diinki-aero) — o visual dele, mais tudo que falta pra virar uma máquina de estudo + gamedev + música + futilidades anos 2000.

## O que instala

- **Desktop:** hyprland · waybar · wofi · eww (widgets rainmeter-style) · swaync · hyprlock · hypridle · kitty
- **Login:** SDDM + sugar-candy com blur total e wallpaper aero
- **Visual:** GTK theme diinki-aero · icons crystal-remix · wallpapers frutiger
- **Hardware (xps9310):** tlp · thermald · fprintd · fwupd · Intel VAAPI · gestos no touchpad
- **Dev (opcional `--dev`):** godot · reaper · aseprite · lmms · ardour · blender · gimp · docker
- **Extras:** wlogout (menu de energia de vidro) · wlsunset (night light) · wf-recorder · cheatsheet de atalhos no `SUPER+/`
- **Fun (opcional `--fun`):** cmatrix · cava · pipes.sh · asciiquarium · tty-clock · peaclock · cool-retro-term · audacious (winamp skins) · Space Cadet Pinball · kmines · aisleriot

## Instalação (EndeavourOS limpo)

```bash
# no EOS, escolhe "no desktop" ou kde mínimo na instalação; depois:
sudo pacman -S git
git clone https://github.com/<seu-user>/aero-station
cd aero-station
./install.sh --all
```

Tarefas rodam **em paralelo** onde dá (pacman tem lock, então pacotes são uma chain; dotfiles/temas rodam em paralelo). **Nada aborta o processo**: cada etapa loga em `logs/<nome>.log` e o resumo final diz o que falhou pra rerodar.

Flags: `--dots` (só configs, sem pkgs) · `--dev` · `--fun` · `--all` · `--no-sddm` · `--no-hw`

## Pós-instalação manual

- **Weather widget:** cria conta no openweathermap.org, pega a API key e edita `config/eww/scripts/weather.sh` (comentado lá dentro). Cronjob a cada 30min com `--getdata`.
- **Digital:** `fprintd-enroll -f right-index-finger`
- **Wallpaper:** `scripts/wallpaper.sh` (picker via wofi, troca desktop + lock juntos)
- **Escala da tela:** se 1920×1200 ficar pequeno, `monitor = eDP-1, preferred, auto, 1.25` em `config/hypr/hyprland.conf`

## Keybinds principais

| bind | ação |
| :--- | :--- |
| `SUPER + Enter` | kitty |
| `SUPER + D` | launcher (wofi) |
| `SUPER + E` | arquivos (caja) |
| `SUPER + Q` | fechar janela |
| `SUPER + F` | fullscreen |
| `SUPER + L` | lock |
| `SUPER + Shift + S` | screenshot de região |
| `SUPER + Shift + V` | histórico do clipboard |
| swipe 3 dedos | troca workspace |

## Créditos

Base visual: [diinki-aero](https://github.com/diinki/diinki-aero) (licença em `LICENSE`). Overlay de sistema, installer e widgets extras: nosso.
