# Instalador Calamares com a marca Gustamac + sessão live
source /tmp/gustamac/config/gustamac.conf
B=/tmp/gustamac/branding
C=/etc/calamares

# ---------- Branding ----------
mkdir -p $C/branding/gustamac
cp $B/calamares/gustamac/* $C/branding/gustamac/
rsvg-convert -w 256 $B/logo.svg -o $C/branding/gustamac/logo.png
rsvg-convert -w 900 -h 506 $B/grub-background.svg -o $C/branding/gustamac/welcome.png

# ---------- Sequência (sem snaps/OEM do Kubuntu) ----------
cat > $C/settings.conf <<'S'
---
modules-search: [ local ]
instances:
- id: before_bootloader_kerncopy
  module: shellprocess
  config: shellprocess_before_bootloader_kerncopy.conf
- id: before_bootloader
  module: contextualprocess
  config: before_bootloader_context.conf
- id: logs
  module: shellprocess
  config: shellprocess_logs.conf
- id: bug-LP#1829805
  module: shellprocess
  config: shellprocess_bug-LP#1829805.conf
- id: add386arch
  module: shellprocess
  config: shellprocess_add386arch.conf
- id: fixconkeys_part1
  module: shellprocess
  config: shellprocess_fixconkeys_part1.conf
- id: fixconkeys_part2
  module: shellprocess
  config: shellprocess_fixconkeys_part2.conf
- id: rmcdrom
  module: shellprocess
  config: shellprocess_rmcdrom.conf
- id: gustamac_post
  module: shellprocess
  config: shellprocess_gustamac_post.conf
sequence:
- show:
  - welcome
  - locale
  - keyboard
  - partition
  - users
  - summary
- exec:
  - partition
  - mount
  - unpackfs
  - machineid
  - fstab
  - locale
  - keyboard
  - localecfg
  - luksbootkeyfile
  - users
  - displaymanager
  - networkcfg
  - hwclock
  - shellprocess@before_bootloader_kerncopy
  - shellprocess@bug-LP#1829805
  - shellprocess@fixconkeys_part1
  - shellprocess@fixconkeys_part2
  - initramfscfg
  - initramfs
  - grubcfg
  - contextualprocess@before_bootloader
  - bootloader
  - shellprocess@add386arch
  - packages
  - shellprocess@gustamac_post
  - shellprocess@rmcdrom
  - shellprocess@logs
  - umount
- show:
  - finished
branding: gustamac
prompt-install: true
dont-chroot: false
oem-setup: false
disable-cancel: false
disable-cancel-during-exec: false
quit-at-end: false
S

# Remove só o que é do live; idiomas extras opcionais (não falha sem internet)
cat > $C/modules/packages.conf <<'S'
backend: apt
update_db: false
skip_if_no_internet: true
operations:
  - remove:
      - casper
      - calamares-settings-kubuntu
      - calamares-settings-ubuntu-common
      - calamares-settings-ubuntu-common-data
      - calamares
      - calamares-data
      - libcalamaresui3.3
      - libcalamares3.3
S

cat > $C/modules/shellprocess_gustamac_post.conf <<'S'
---
dontChroot: false
timeout: 600
script:
  - "-rm -f /etc/sddm.conf.d/autologin.conf /etc/sddm.conf.d/zz-live.conf"
  - "-rm -f /etc/xdg/autostart/gustamac-installer-icon.desktop"
  - "-rm -f /etc/sudoers.d/gustamac-live"
  - "-systemctl enable earlyoom fstrim.timer power-profiles-daemon gustamac-power-auto.service"
  - "-update-grub"
S

# Copia as duas camadas do pendrive (sistema + apps Flatpak) para o disco
cat > $C/modules/unpackfs.conf <<'S'
---
unpack:
    -   source: "/cdrom/casper/filesystem.squashfs"
        sourcefs: "squashfs"
        destination: ""
    -   source: "/cdrom/casper/flatpak.squashfs"
        sourcefs: "squashfs"
        destination: ""
        optional: true
S

# GRUB EFI e shim assinados já vêm na imagem: não depender do pool do CD (o Gustamac não tem cdrom.sources)
cat > $C/modules/before_bootloader_context.conf <<'S'
---
firmwareType:
    bios: "-/bin/true"
    "*": "-/bin/true"
S
cat > $C/modules/shellprocess_rmcdrom.conf <<'S'
---
dontChroot: true
timeout: 30
script:
    - "-rm -f ${ROOT}/etc/apt/sources.list.d/cdrom.sources"
    - "-umount ${ROOT}/cdrom"
    - "-rmdir ${ROOT}/cdrom"
S

# Padrões do instalador: ext4 (snapshots Timeshift via rsync), swap só zram
sed -i -e 's/^defaultFileSystemType:.*/defaultFileSystemType: "ext4"/' $C/modules/partition.conf || true
grep -q '^userSwapChoices' $C/modules/partition.conf || cat >> $C/modules/partition.conf <<'S'
userSwapChoices:
  - none
initialSwapChoice: none
S
sed -i 's/^initialSwapChoice:.*/initialSwapChoice: none/' $C/modules/partition.conf
cat > $C/modules/welcome.conf <<'S'
---
showSupportUrl: true
showKnownIssuesUrl: false
showReleaseNotesUrl: false
requirements:
    requiredStorage: 25
    requiredRam: 2.0
    internetCheckUrl: http://connectivity-check.ubuntu.com
    check: [ storage, ram, power, root, screen ]
    required: [ storage, ram, root ]
S
cat > $C/modules/users.conf <<'S'
---
defaultGroups:
    - adm
    - cdrom
    - dip
    - plugdev
    - sudo
    - users
    - video
    - render
    - input
    - netdev
    - bluetooth
    - gamemode
autologinGroup: autologin
doAutologin: false
sudoersGroup: sudo
setRootPassword: false
doReusePassword: false
passwordRequirements:
    minLength: 1
allowWeakPasswords: true
allowWeakPasswordsDefault: true
user:
  shell: /bin/bash
hostname:
  location: EtcFile
  writeHostsFile: true
  template: "gustamac-${cpu}"
S

# ---------- Ícone "Instalar Gustamac" ----------
cat > /usr/share/applications/gustamac-install.desktop <<'D'
[Desktop Entry]
Type=Application
Name=Instalar Gustamac
Comment=Instalar o Gustamac neste computador
Exec=sudo -E /usr/bin/calamares-launch-normal
Icon=gustamac-logo
Terminal=false
Categories=Qt;System;
D
rm -f /usr/share/applications/kubuntu-calamares.desktop /usr/share/applications/calamares-launch-oem.desktop
sed -i "s/sudo -H -u kubuntu firefox/sudo -H -u $LIVE_USER flatpak run org.mozilla.firefox/" /usr/bin/calamares-launch-normal

# ---------- Sessão live (casper) ----------
cat > /etc/casper.conf <<S
export USERNAME="$LIVE_USER"
export USERFULLNAME="Gustamac Live"
export HOST="$DISTRO_ID"
export BUILD_SYSTEM="Ubuntu"
export FLAVOUR="Gustamac"
S
# atalho na área de trabalho do live + sessão Plasma Wayland automática
mkdir -p /etc/xdg/autostart
cat > /usr/local/bin/gustamac-live-setup <<'S'
#!/bin/bash
grep -q boot=casper /proc/cmdline || exit 0
# pendrive live: sem bloqueio de tela e sem apagar a tela durante os testes
kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock false
kwriteconfig6 --file kscreenlockerrc --group Daemon --key LockOnResume false
kwriteconfig6 --file powerdevilrc --group AC --group Display --key TurnOffDisplayWhenIdle false
kwriteconfig6 --file powerdevilrc --group AC --group SuspendAndShutdown --key AutoSuspendAction 0
qdbus6 org.freedesktop.ScreenSaver /ScreenSaver org.kde.screensaver.configure >/dev/null 2>&1 || true
d=$(xdg-user-dir DESKTOP); mkdir -p "$d"
cp /usr/share/applications/gustamac-install.desktop "$d/"; chmod +x "$d/gustamac-install.desktop"
cp /tmp/gustamac-docs/*.md "$d/" 2>/dev/null || true
S
chmod 755 /usr/local/bin/gustamac-live-setup
cat > /etc/xdg/autostart/gustamac-installer-icon.desktop <<'S'
[Desktop Entry]
Type=Application
Name=Gustamac live
Exec=/usr/local/bin/gustamac-live-setup
NoDisplay=true
OnlyShowIn=KDE;
S
mkdir -p /etc/sddm.conf.d
# casper cria o autologin do SDDM; garantimos que seja a sessão Wayland
cat > /etc/sddm.conf.d/zz-live.conf <<S
[Autologin]
Session=plasma
S

# Ferramentas de teste no live (checklist de hardware e estresse)
install -Dm755 /tmp/gustamac/tools/gustamac-hwcheck /usr/local/bin/gustamac-hwcheck
install -Dm755 /tmp/gustamac/tools/gustamac-stress /usr/local/bin/gustamac-stress
