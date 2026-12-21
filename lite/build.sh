#!/usr/bin/env bash
# =====================================================================
#  Gustamac Lite — gera a ISO (Debian 13 "trixie" + XFCE) com live-build
#  Uso (num Debian 13 ou Ubuntu 24.04+, como root):
#      sudo ./build.sh            -> gera out/gustamac-lite-amd64.iso
#      sudo ./build.sh limpar     -> apaga tudo e começa do zero
#  Precisa de internet e ~25 GB livres. Demora de 30 a 90 minutos.
# =====================================================================
set -Eeuo pipefail
cd "$(dirname "$0")"
LITE="$PWD"; REPO="$(cd .. && pwd)"

log(){ printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
die(){ printf '\033[1;31mERRO: %s\033[0m\n' "$*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || die "rode como root: sudo ./build.sh"

# 1) Ferramentas no computador que gera a ISO
log "Instalando live-build e ferramentas"
apt-get update -qq
apt-get install -y -qq live-build debootstrap squashfs-tools xorriso mtools dosfstools \
  curl ca-certificates gnupg >/dev/null
# live-build do Ubuntu às vezes não conhece "trixie": ensina o debootstrap
[[ -e /usr/share/debootstrap/scripts/trixie ]] || ln -s sid /usr/share/debootstrap/scripts/trixie

# 2) Arte do Gustamac (logo, papéis de parede, Plymouth, Calamares) vai para dentro do sistema
log "Copiando identidade visual"
B=config/includes.chroot/usr/share/gustamac/branding
rm -rf "$B"; mkdir -p "$B"
cp -r "$REPO/branding/." "$B/"

# 3) Chave do repositório do Waydroid (Android) — baixada agora para o build não depender disso depois
mkdir -p config/archives
curl -fsSL https://repo.waydro.id/waydroid.gpg -o config/archives/waydroid.key.chroot \
  || die "não consegui baixar a chave do Waydroid (internet?)"
cp config/archives/waydroid.key.chroot config/archives/waydroid.key.binary
echo "deb https://repo.waydro.id/ trixie main" > config/archives/waydroid.list.chroot
cp config/archives/waydroid.list.chroot config/archives/waydroid.list.binary

# 4) Build
if [[ "${1:-}" == "limpar" ]]; then lb clean --purge; fi
lb clean 2>/dev/null || true
lb config
log "Gerando a ISO (demora)…"
lb build 2>&1 | tee build.log
ISO=$(ls -1 *.iso 2>/dev/null | head -1) || true
[[ -n "${ISO:-}" && -s "$ISO" ]] || die "a ISO não foi gerada — veja lite/build.log"
mkdir -p out; mv "$ISO" out/gustamac-lite-amd64.iso
(cd out && sha256sum gustamac-lite-amd64.iso > gustamac-lite-amd64.iso.sha256)
log "PRONTO: lite/out/gustamac-lite-amd64.iso ($(du -h out/gustamac-lite-amd64.iso | cut -f1))"
