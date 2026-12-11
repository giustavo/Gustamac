#!/usr/bin/env bash
# =====================================================================
#  Gustamac — gerador da ISO
#  Uso:  sudo ./build.sh            (build completo)
#        sudo SKIP_FLATPAK=1 ./build.sh   (sem Steam/Sober/Firefox Flatpak)
#  Precisa rodar em Ubuntu 26.04 (ou dentro de um container ubuntu:26.04
#  com --privileged). O GitHub Actions já faz isso sozinho.
# =====================================================================
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$ROOT_DIR/config/gustamac.conf"

WORK="${WORK:-$ROOT_DIR/work}"
CHROOT="$WORK/chroot"
ISO_DIR="$WORK/iso"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/out}"
ISO_NAME="${DISTRO_ID}-${DISTRO_VERSION}-${ARCH}.iso"
export SKIP_FLATPAK="${SKIP_FLATPAK:-0}"

log()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
die()  { printf '\033[1;31mERRO: %s\033[0m\n' "$*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "rode como root (sudo ./build.sh)"

umount_chroot() {
  for m in dev/pts dev proc sys run tmp/gustamac; do
    mountpoint -q "$CHROOT/$m" 2>/dev/null && umount -lf "$CHROOT/$m" || true
  done
}
trap umount_chroot EXIT

host_deps() {
  log "Instalando ferramentas de build no host"
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq debootstrap squashfs-tools xorriso grub-pc-bin \
    grub-efi-amd64-bin mtools dosfstools librsvg2-bin python3 git rsync zstd >/dev/null
  # debootstrap de versões antigas pode não conhecer "resolute"
  [[ -e /usr/share/debootstrap/scripts/$UBUNTU_SUITE ]] || \
    ln -s gutsy "/usr/share/debootstrap/scripts/$UBUNTU_SUITE"
}

bootstrap() {
  if [[ -f "$WORK/.bootstrap-done" ]]; then log "Base já existe, reaproveitando"; return; fi
  log "Criando base Ubuntu $UBUNTU_SUITE (debootstrap)"
  rm -rf "$CHROOT"; mkdir -p "$CHROOT"
  debootstrap --arch="$ARCH" --components=main,restricted,universe,multiverse \
    "$UBUNTU_SUITE" "$CHROOT" "$UBUNTU_MIRROR"
  touch "$WORK/.bootstrap-done"
}

prepare_chroot() {
  log "Preparando chroot"
  mount --bind /dev "$CHROOT/dev"
  mount --bind /dev/pts "$CHROOT/dev/pts"
  mount -t proc proc "$CHROOT/proc"
  mount -t sysfs sys "$CHROOT/sys"
  mount -t tmpfs tmpfs "$CHROOT/run"
  rm -f "$CHROOT/etc/resolv.conf"; cp -L /etc/resolv.conf "$CHROOT/etc/resolv.conf"
  # nenhum serviço sobe durante o build
  printf '#!/bin/sh\nexit 101\n' > "$CHROOT/usr/sbin/policy-rc.d"; chmod +x "$CHROOT/usr/sbin/policy-rc.d"

  # projeto inteiro visível no chroot em /tmp/gustamac
  mkdir -p "$CHROOT/tmp/gustamac"
  mount --bind "$ROOT_DIR" "$CHROOT/tmp/gustamac"
  mount -o remount,bind,ro "$CHROOT/tmp/gustamac"   # o chroot nunca altera o projeto
}

run_chroot_scripts() {
  # Se o host usa proxy HTTPS (redes corporativas/sandbox), repassa ao chroot. No GitHub não há.
  local extra=()
  if [[ -n "${https_proxy:-${HTTPS_PROXY:-}}" ]]; then
    extra+=("https_proxy=${https_proxy:-$HTTPS_PROXY}" "HTTPS_PROXY=${https_proxy:-$HTTPS_PROXY}")
  fi
  local ca="${SSL_CERT_FILE:-${CURL_CA_BUNDLE:-}}"
  if [[ -n "$ca" && -f "$ca" ]]; then
    cp "$ca" "$CHROOT/run/host-ca.crt"     # /run é tmpfs: não vai para a ISO
    extra+=(GIT_SSL_CAINFO=/run/host-ca.crt CURL_CA_BUNDLE=/run/host-ca.crt SSL_CERT_FILE=/run/host-ca.crt)
  fi
  for s in "$ROOT_DIR"/chroot/[0-9]*.sh; do
    log "chroot: $(basename "$s")"
    chroot "$CHROOT" /usr/bin/env -i HOME=/root PATH=/usr/sbin:/usr/bin:/sbin:/bin \
      LANG=C.UTF-8 DEBIAN_FRONTEND=noninteractive SKIP_FLATPAK="$SKIP_FLATPAK" "${extra[@]}" \
      /bin/bash -Eeuo pipefail "/tmp/gustamac/chroot/$(basename "$s")"
  done
}

finish_chroot() {
  rm -f "$CHROOT/usr/sbin/policy-rc.d"
  ln -sf ../run/systemd/resolve/stub-resolv.conf "$CHROOT/etc/resolv.conf"
  umount_chroot
}

make_iso_tree() {
  log "Montando árvore da ISO"
  rm -rf "$ISO_DIR"; mkdir -p "$ISO_DIR"/{casper,boot/grub,EFI/boot,.disk}

  local kver; kver=$(ls "$CHROOT"/boot/vmlinuz-* | sort -V | tail -1 | sed 's|.*/vmlinuz-||')
  cp "$CHROOT/boot/vmlinuz-$kver" "$ISO_DIR/casper/vmlinuz"
  cp "$CHROOT/boot/initrd.img-$kver" "$ISO_DIR/casper/initrd"

  chroot "$CHROOT" dpkg-query -W --showformat='${Package} ${Version}\n' > "$ISO_DIR/casper/filesystem.manifest"
  # pacotes que saem do sistema instalado (o Calamares remove)
  grep -v '^#' "$ROOT_DIR/config/packages-remove.list" | grep -v '^$' > "$ISO_DIR/casper/filesystem.manifest-remove" || true

  log "Comprimindo sistema (squashfs zstd) — demora"
  # Dois arquivos, cada um < 4 GB: o Linux lê mal arquivos > 4 GB direto da ISO (multi-extent).
  # O casper monta todos os /casper/*.squashfs em camadas, e o Calamares copia os dois.
  mksquashfs "$CHROOT" "$ISO_DIR/casper/filesystem.squashfs" -noappend -comp zstd \
    -Xcompression-level 19 -b 1M -e boot/grub -e tmp/gustamac -e var/lib/flatpak
  local fp="$WORK/flatpak-layer"
  rm -rf "$fp"; mkdir -p "$fp/var/lib/flatpak"
  if [ -d "$CHROOT/var/lib/flatpak" ]; then
    mount --bind "$CHROOT/var/lib/flatpak" "$fp/var/lib/flatpak"
    mksquashfs "$fp" "$ISO_DIR/casper/flatpak.squashfs" -noappend -comp zstd -Xcompression-level 19 -b 1M
    umount "$fp/var/lib/flatpak"
  fi
  for f in "$ISO_DIR"/casper/*.squashfs; do
    sz=$(stat -c %s "$f"); log "$(basename "$f"): $((sz/1048576)) MB"
    [ "$sz" -lt 4294967296 ] || die "$(basename "$f") passou de 4 GB: divida em mais camadas"
  done
  du -sx --block-size=1 "$CHROOT" | cut -f1 > "$ISO_DIR/casper/filesystem.size"

  echo "$DISTRO_NAME $DISTRO_VERSION \"$DISTRO_CODENAME\" - $ARCH ($(date +%Y%m%d))" > "$ISO_DIR/.disk/info"
  touch "$ISO_DIR/.disk/base_installable"
  echo "full_cd/single" > "$ISO_DIR/.disk/cd_type"
  sed -e "s/@NAME@/$DISTRO_NAME/g" -e "s/@VERSION@/$DISTRO_VERSION/g" \
      -e "s/@LOCALE@/$DEFAULT_LOCALE/g" -e "s/@KEYMAP@/$DEFAULT_KEYMAP/g" \
      "$ROOT_DIR/iso/grub.cfg" > "$ISO_DIR/boot/grub/grub.cfg"
  cp "$ROOT_DIR/iso/grub-theme.cfg" "$ISO_DIR/boot/grub/" 2>/dev/null || true
  mkdir -p "$ISO_DIR/boot/grub/fonts"
  cp "$CHROOT/usr/share/grub/unicode.pf2" "$ISO_DIR/boot/grub/fonts/" 2>/dev/null || true
  rsvg-convert -w 1920 -h 1080 "$ROOT_DIR/branding/grub-background.svg" -o "$ISO_DIR/boot/grub/background.png"

  # ---------- UEFI (Secure Boot via shim assinado) ----------
  cp "$CHROOT/usr/lib/shim/shimx64.efi.signed.latest" "$ISO_DIR/EFI/boot/bootx64.efi" 2>/dev/null || \
    cp "$CHROOT/usr/lib/shim/shimx64.efi.signed" "$ISO_DIR/EFI/boot/bootx64.efi"
  cp "$CHROOT/usr/lib/shim/mmx64.efi" "$ISO_DIR/EFI/boot/mmx64.efi"
  cp "$CHROOT/usr/lib/grub/x86_64-efi-signed/gcdx64.efi.signed" "$ISO_DIR/EFI/boot/grubx64.efi"
  # o grub assinado do Ubuntu procura /EFI/ubuntu/grub.cfg no próprio ESP
  mkdir -p "$ISO_DIR/EFI/ubuntu"
  printf 'search --set=root --file /.disk/info\nset prefix=($root)/boot/grub\nconfigfile $prefix/grub.cfg\n' \
    > "$ISO_DIR/EFI/ubuntu/grub.cfg"

  local efiimg="$WORK/efi.img"
  rm -f "$efiimg"; mkfs.msdos -C "$efiimg" 10240 >/dev/null
  mmd -i "$efiimg" ::/EFI ::/EFI/boot ::/EFI/ubuntu
  mcopy -i "$efiimg" "$ISO_DIR"/EFI/boot/* ::/EFI/boot/
  mcopy -i "$efiimg" "$ISO_DIR/EFI/ubuntu/grub.cfg" ::/EFI/ubuntu/

  # ---------- BIOS legado ----------
  mkdir -p "$ISO_DIR/boot/grub/i386-pc"
  grub-mkimage -O i386-pc-eltorito -p /boot/grub -o "$ISO_DIR/boot/grub/i386-pc/eltorito.img" \
    biosdisk iso9660 part_msdos part_gpt fat ext2 normal search search_fs_file configfile \
    linux gzio all_video gfxterm gfxmenu png font echo test loopback
  cp -r /usr/lib/grub/i386-pc/*.mod "$ISO_DIR/boot/grub/i386-pc/"
  cp /usr/lib/grub/i386-pc/boot_hybrid.img "$WORK/boot_hybrid.img"

  EFI_IMG="$efiimg"
}

make_iso() {
  local efiimg="$EFI_IMG"
  log "Gerando ISO híbrida (UEFI + BIOS, gravável com Rufus/Ventoy/Etcher)"
  mkdir -p "$OUT_DIR"
  xorriso -as mkisofs -iso-level 3 -r -V "${DISTRO_NAME^^}_${DISTRO_VERSION//./_}" -J -joliet-long -l \
    -o "$OUT_DIR/$ISO_NAME" \
    --grub2-mbr "$WORK/boot_hybrid.img" -partition_offset 16 --mbr-force-bootable \
    -append_partition 2 0xef "$efiimg" -appended_part_as_gpt \
    -iso_mbr_part_type a2a0d0eb-e5b9-3344-87c0-68b6b72699c7 \
    -c /boot.catalog \
    -b /boot/grub/i386-pc/eltorito.img -no-emul-boot -boot-load-size 4 -boot-info-table --grub2-boot-info \
    -eltorito-alt-boot -e '--interval:appended_partition_2:::' -no-emul-boot \
    "$ISO_DIR"
  (cd "$OUT_DIR" && sha256sum "$ISO_NAME" > "$ISO_NAME.sha256")
  log "ISO pronta: $OUT_DIR/$ISO_NAME ($(du -h "$OUT_DIR/$ISO_NAME" | cut -f1))"
}

main() {
  host_deps
  mkdir -p "$WORK"
  bootstrap
  prepare_chroot
  run_chroot_scripts
  finish_chroot
  make_iso_tree
  make_iso
}
main "$@"
