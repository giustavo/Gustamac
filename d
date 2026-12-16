#!/bin/bash
# Gustamac: troca a dock do Plasma pela Latte Dock NG (efeito lupa / zoom parabólico).
# Uso (como usuário normal, NÃO com sudo):
#   curl -L raw.githubusercontent.com/giustavo/Gustamac/main/d | bash
# Desfazer:
#   curl -L raw.githubusercontent.com/giustavo/Gustamac/main/d | bash -s desfazer
set -e
QD=$(command -v qdbus6 || command -v qdbus)
CFG=~/.config/plasma-org.kde.plasma.desktop-appletsrc

if [ "$1" = "desfazer" ]; then
  pkill -x latte-dock-ng || true
  rm -f ~/.config/autostart/*latte*.desktop
  if [ -f "$CFG.antes-da-lupa" ]; then
    cp "$CFG.antes-da-lupa" "$CFG"
    systemctl --user restart plasma-plasmashell.service
  fi
  echo "PRONTO: a dock original do Gustamac voltou."
  exit 0
fi

echo "== Instalando a Latte Dock NG (vai pedir sua senha) =="
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://ruizhi-lab.github.io/latte-dock-ng/latte-dock-ng-archive-keyring.gpg \
  | sudo tee /etc/apt/keyrings/latte-dock-ng.gpg >/dev/null
sudo chmod 0644 /etc/apt/keyrings/latte-dock-ng.gpg
echo 'deb [arch=amd64 signed-by=/etc/apt/keyrings/latte-dock-ng.gpg] https://ruizhi-lab.github.io/latte-dock-ng ubuntu main' \
  | sudo tee /etc/apt/sources.list.d/latte-dock-ng.list >/dev/null
sudo apt-get update
sudo apt-get install -y latte-dock-ng

echo "== Trocando a dock =="
[ -f "$CFG.antes-da-lupa" ] || cp "$CFG" "$CFG.antes-da-lupa"     # cópia para desfazer
# remove só a dock de baixo do Plasma (a barra de cima continua)
$QD org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
  'panels().forEach(function(p){ if (p.location == "bottom") p.remove(); })'

# Latte abre sozinha ao ligar
mkdir -p ~/.config/autostart
DESK=$(ls /usr/share/applications/*latte*.desktop 2>/dev/null | head -1)
if [ -n "$DESK" ]; then cp "$DESK" ~/.config/autostart/; fi

nohup latte-dock-ng >/dev/null 2>&1 &
sleep 3
echo
echo "PRONTO! A nova dock com efeito lupa está embaixo."
echo "Para ajustar: botão direito na dock > Editar dock (tamanho, zoom, transparência)."
echo "Para voltar à dock antiga:  curl -L raw.githubusercontent.com/giustavo/Gustamac/main/d | bash -s desfazer"
