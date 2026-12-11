# Identidade do sistema, GRUB do sistema instalado, initramfs e limpeza
source /tmp/gustamac/config/gustamac.conf

# ---------- os-release (nome Gustamac; ID=ubuntu só por compatibilidade com apps) ----------
dpkg-divert --quiet --local --rename --add /usr/lib/os-release || true
cat > /usr/lib/os-release <<EOF
PRETTY_NAME="$DISTRO_NAME $DISTRO_VERSION ($DISTRO_CODENAME)"
NAME="$DISTRO_NAME"
VERSION_ID="$DISTRO_VERSION"
VERSION="$DISTRO_VERSION ($DISTRO_CODENAME)"
VERSION_CODENAME=$UBUNTU_SUITE
ID=ubuntu
ID_LIKE=debian
VARIANT="$DISTRO_NAME"
VARIANT_ID=$DISTRO_ID
UBUNTU_CODENAME=$UBUNTU_SUITE
HOME_URL="https://github.com/giustavo/Gustamac"
SUPPORT_URL="https://github.com/giustavo/Gustamac/issues"
BUG_REPORT_URL="https://github.com/giustavo/Gustamac/issues"
LOGO=gustamac-logo
EOF
ln -sf ../usr/lib/os-release /etc/os-release
cat > /etc/lsb-release <<EOF
DISTRIB_ID=$DISTRO_NAME
DISTRIB_RELEASE=$DISTRO_VERSION
DISTRIB_CODENAME=$UBUNTU_SUITE
DISTRIB_DESCRIPTION="$DISTRO_NAME $DISTRO_VERSION"
EOF
echo "$DISTRO_NAME $DISTRO_VERSION \\n \\l" > /etc/issue

# Ajustes > Sobre este sistema
mkdir -p /etc/xdg
cat > /etc/xdg/kcm-about-distrorc <<EOF
[General]
LogoPath=/usr/share/icons/hicolor/scalable/apps/gustamac-logo.svg
Website=https://github.com/giustavo/Gustamac
Variant=$DISTRO_CODENAME
EOF

# ---------- GRUB do sistema instalado: rápido, silencioso, com tela de boot ----------
mkdir -p /etc/default/grub.d /boot/grub
rsvg-convert -w 1920 -h 1080 /tmp/gustamac/branding/grub-background.svg -o /usr/share/backgrounds/gustamac-grub.png 2>/dev/null || {
  mkdir -p /usr/share/backgrounds; rsvg-convert -w 1920 -h 1080 /tmp/gustamac/branding/grub-background.svg -o /usr/share/backgrounds/gustamac-grub.png; }
cat > /etc/default/grub.d/90-gustamac.cfg <<'EOF'
GRUB_DISTRIBUTOR="Gustamac"
GRUB_TIMEOUT_STYLE=hidden
GRUB_TIMEOUT=2
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=3 rd.udev.log_level=3 vt.global_cursor_default=0 nowatchdog"
GRUB_BACKGROUND="/usr/share/backgrounds/gustamac-grub.png"
GRUB_GFXMODE=auto
GRUB_DISABLE_OS_PROBER=false
EOF
# blacklist do watchdog Intel (boot e desligamento mais rápidos)
echo "blacklist iTCO_wdt" > /etc/modprobe.d/gustamac-nowatchdog.conf

# ---------- Docs de teste disponíveis no live ----------
mkdir -p /usr/share/doc/gustamac
cp /tmp/gustamac/docs/*.md /usr/share/doc/gustamac/ 2>/dev/null || true

# ---------- initramfs com Plymouth e casper ----------
echo "FRAMEBUFFER=y" > /etc/initramfs-tools/conf.d/splash
update-initramfs -u -k all

# ---------- Limpeza ----------
apt-get autoremove -y --purge
apt-get clean
rm -rf /var/lib/apt/lists/* /var/cache/apt/*.bin /var/tmp/* /root/.cache 2>/dev/null || true
# /tmp/gustamac é o projeto montado: NUNCA apagar
find /tmp -mindepth 1 -maxdepth 1 ! -name gustamac -exec rm -rf {} + 2>/dev/null || true
rm -f /var/lib/dbus/machine-id; : > /etc/machine-id
rm -f /etc/ssh/ssh_host_* 2>/dev/null || true
find /var/log -type f -exec truncate -s 0 {} + 2>/dev/null || true
