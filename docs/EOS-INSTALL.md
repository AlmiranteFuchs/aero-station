# Instalando o EndeavourOS no XPS 9310

Checklist pro primeiro boot do notebook. ~30 min de instalação + `./install.sh`.

## Antes de começar

- Pendrive com o ISO mais novo do EndeavourOS (balenaEtcher/Ventoy)
- Carregador USB-C ligado (instalação pode demorar e a bateria vem meio zoada de uso corporativo)
- Wi-Fi funcionando — o instalador online do EOS baixa os pacotes na hora

## BIOS (F12 no boot)

1. **System Configuration → SATA/NVMe Operation**: se estiver `RAID On`, troca pra `AHCI`. Sem isso o Linux pode nem enxergar o SSD.
2. **Secure Boot**: pode deixar `Enabled`? EOS não assina bootloader — **desativa** pra evitar dor de cabeça.
3. **Thunderbolt/UEFI Boot**: deixa padrão.
4. Aproveita e roda **SupportAssist OS Recovery → Hardware Check** (5 min) pra ver se a "bomba" veio saudável.

## Instalador (Calamares)

- **Desktop**: escolhe **"No Desktop"** (ou o mínimo) — o aero-station instala o Hyprland inteiro, um DE completo só adiciona peso e configs conflitantes.
- **Particionamento**: Erase disk tá ótimo (máquina dedicada). Se quiser dual boot depois, separa espaço agora.
- **Filesystem**: ext4 ou btrfs (btrfs dá snapshots de graça com snapper, legal pra máquina de estudo — mas ext4 é mais simples).
- **Swap**: se RAM for 8GB, swap de 4-8GB ou zram (o install.sh não configura zram ainda).
- **Bootloader**: systemd-boot (padrão EOS) tá ótimo.
- **Locale**: `pt_BR` se quiser, mas mantém `en_US` evita mensagens de erro traduzidas estranhas no terminal. Teclado `us` (o XPS é ANSI).
- Usuário/senha normal; hostname sugestão: `aero-xps` ou o que quiser.

## Pós-instalação mínima

```bash
sudo pacman -Syu
sudo pacman -S git
git clone https://github.com/AlmiranteFuchs/aero-station
cd aero-station
./install.sh --all
reboot
```

Depois do reboot entra no SDDM aero → sessão Hyprland → abre o kitty e roda `bash ~/aero-station/scripts/first-run.sh` pra conferir o que falta.

## Se algo der errado

- **Tela preta no boot**: checa se sddm subiu (`systemctl status sddm`), tenta TTY (Ctrl+Alt+F3) e olha `~/aero-station/logs/`.
- **Sem Wi-Fi**: `nmtui` — o Intel AX do XPS funciona nativo, se não aparece é porque NetworkManager não subiu.
- **Waybar/eww não abrem**: confere se os symlinks em `~/.config` existem (`ls -la ~/.config`).
