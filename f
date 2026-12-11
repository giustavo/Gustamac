#!/bin/bash
# Correção do instalador Gustamac 1.0 (erro cdrom.sources). Uso no modo pendrive:
#   curl -L raw.githubusercontent.com/giustavo/Gustamac/main/f | sudo bash
set -e
printf 'firmwareType:\n    bios: "-/bin/true"\n    "*": "-/bin/true"\n' > /etc/calamares/modules/before_bootloader_context.conf
printf -- '---\ndontChroot: true\ntimeout: 30\nscript:\n    - "-rm -f ${ROOT}/etc/apt/sources.list.d/cdrom.sources"\n    - "-umount ${ROOT}/cdrom"\n    - "-rmdir ${ROOT}/cdrom"\n' > /etc/calamares/modules/shellprocess_rmcdrom.conf
echo
echo "PRONTO! Agora abra o 'Instalar Gustamac' e instale do começo."
