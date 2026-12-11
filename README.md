# Gustamac

Sistema operacional baseado em **Ubuntu 26.04 LTS + KDE Plasma 6.6 (Wayland)**, com visual de vidro
inspirado no macOS, otimizado para o **Lenovo IdeaPad S145** (i3-8130U, Intel UHD 620, Wi-Fi Intel AC 3165,
Bluetooth Intel, 12 GB RAM, SSD).

![logo](branding/logo.svg)

## Baixar
Vá na aba **Releases** deste repositório → baixe as partes da ISO e o `juntar-iso.bat` → siga
[docs/INSTALAR-NO-WINDOWS.md](docs/INSTALAR-NO-WINDOWS.md).

## O que vem nele
| Área | O que foi feito |
|---|---|
| Base | Ubuntu 26.04 LTS (suporte até 2031), kernel 7.0, só repositórios oficiais, **sem Snap** |
| Visual | Vidro "Liquid Glass" (KWin Better Blur DX com refração), WhiteSur Liquid, Kvantum translúcido, fonte Inter, semáforo à esquerda, efeito gênio, papéis de parede originais, claro/escuro automático por horário |
| Barra/Dock | Barra superior de vidro (logo + menu do sistema, menu global, bandeja, relógio) e dock flutuante centralizada com Launchpad e lixeira |
| Mac-like | Spotlight (Ctrl+Espaço), Launchpad (Meta+A), Mission Control (gesto 4 dedos / Meta+↑), atalhos ⌘ = tecla Windows |
| Estabilidade | zram (zstd), swappiness para zram, earlyoom (fecha só o app culpado), TRIM, journal pequeno, Baloo só nomes, serviços inúteis desligados |
| Energia | Equilibrado na tomada, economia na bateria (automático), thermald |
| Segurança | Ponto de restauração Timeshift **antes de toda atualização**; atualizações de segurança automáticas |
| Hardware | Ajustes para iwlwifi AC 3165, VA-API iHD com HuC, PipeWire + codecs Bluetooth de alta qualidade, tampa suspende |
| Apps | Firefox, Steam, Roblox (Sober) e Claude na Dock: instalam sozinhos no primeiro clique (ISO menor). Central de Apps (Discover + Flathub) |
| .exe / .apk | Duplo clique abre. Wine e Waydroid ficam invisíveis e só rodam quando usados |
| Efeitos adaptativos | Vidro desliga sozinho durante jogos e com bateria fraca |

## Estrutura
```
build.sh                 gera a ISO (sudo ./build.sh)
config/                  nome, versões e lista de pacotes
chroot/NN-*.sh           etapas de montagem do sistema, em ordem
rootfs/                  scripts do Gustamac (tema automático, .exe, .apk, efeitos)
branding/                logo, papéis de parede, boot, login, instalador
iso/grub.cfg             menu do pendrive
tools/                   checklist de hardware, teste de estresse, juntar-iso.bat
.github/workflows/       o GitHub gera e publica a ISO sozinho
```

## Gerar a ISO você mesmo (Linux)
```bash
sudo ./build.sh                    # completo (precisa de internet e ~40 GB livres)
sudo SKIP_FLATPAK=1 ./build.sh     # teste rápido, sem Steam/Roblox/Firefox
```
No GitHub: aba **Actions → Gerar ISO do Gustamac → Run workflow**.

## Limitações honestas
Veja [docs/O-QUE-ESPERAR.md](docs/O-QUE-ESPERAR.md).

## Licenças
Scripts do Gustamac: GPL-3.0. Temas WhiteSur (vinceliuice) e Better Blur DX (xarblu): GPL-3.0.
Logo e papéis de parede: originais do Gustamac. Nenhuma marca, ícone, fonte ou imagem da Apple é usada.
