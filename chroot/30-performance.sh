# SEM TRAVAMENTOS: memória, energia, SSD, serviços e snapshots

# ---------- zram: swap comprimida na RAM (12 GB -> até 6 GB extra de zram) ----------
cat > /etc/systemd/zram-generator.conf <<'EOF'
[zram0]
zram-size = min(ram / 2, 8192)
compression-algorithm = zstd
swap-priority = 100
fs-type = swap
EOF

# ---------- Memória: ajustes recomendados para zram ----------
cat > /etc/sysctl.d/90-gustamac-performance.conf <<'EOF'
# zram é muito mais rápida que disco: swappiness alta é o certo com zram
vm.swappiness = 150
vm.page-cluster = 0
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125
# mantém o cache de pastas/arquivos por mais tempo (Dolphin e busca mais rápidos)
vm.vfs_cache_pressure = 50
# escrita em disco mais suave (evita engasgos ao copiar arquivos grandes)
vm.dirty_bytes = 268435456
vm.dirty_background_bytes = 67108864
# muitos arquivos observados (IDEs, Steam, Dolphin)
fs.inotify.max_user_watches = 524288
# jogos (Proton) precisam de muitos mapeamentos de memória
vm.max_map_count = 2147483642
kernel.split_lock_mitigate = 0
EOF

# ---------- earlyoom: se a RAM acabar, fecha SÓ o app problemático ----------
cat > /etc/default/earlyoom <<'EOF'
# Age com 4% de RAM livre e 10% de swap livre; avisa na tela; nunca mata a interface.
EARLYOOM_ARGS="-m 4 -s 10 -r 0 -n -g --avoid '(^|/)(init|systemd.*|kwin_wayland|plasmashell|sddm.*|Xwayland|pipewire.*|wireplumber|dbus.*|NetworkManager|ksmserver|kded6)$' --prefer '(^|/)(Web Content|Isolated Web Co|chrome|chromium|firefox|electron|java|wine.*|.*\.exe|steamwebhelper)$'"
EOF
systemctl enable earlyoom
systemctl disable systemd-oomd 2>/dev/null || true
systemctl mask systemd-oomd 2>/dev/null || true

# ---------- SSD: TRIM semanal ----------
systemctl enable fstrim.timer

# ---------- Logs pequenos (menos escrita no SSD) ----------
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/10-gustamac.conf <<'EOF'
[Journal]
SystemMaxUse=200M
RuntimeMaxUse=50M
EOF

# ---------- Energia: equilibrado na tomada, economia na bateria ----------
install -Dm755 /dev/stdin /usr/local/sbin/gustamac-power-auto <<'EOF'
#!/bin/sh
# Escolhe o perfil de energia conforme a fonte: tomada=equilibrado, bateria=economia.
online=0
for s in /sys/class/power_supply/*; do
  [ "$(cat "$s/type" 2>/dev/null)" = "Mains" ] && [ "$(cat "$s/online" 2>/dev/null)" = "1" ] && online=1
done
if [ "$online" = 1 ]; then profile=balanced; else profile=power-saver; fi
command -v powerprofilesctl >/dev/null && powerprofilesctl set "$profile" 2>/dev/null
exit 0
EOF
cat > /etc/udev/rules.d/90-gustamac-power.rules <<'EOF'
SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ACTION=="change", RUN+="/usr/local/sbin/gustamac-power-auto"
EOF
cat > /etc/systemd/system/gustamac-power-auto.service <<'EOF'
[Unit]
Description=Gustamac: perfil de energia conforme tomada/bateria
After=power-profiles-daemon.service
Wants=power-profiles-daemon.service
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/gustamac-power-auto
[Install]
WantedBy=multi-user.target
EOF
systemctl enable power-profiles-daemon thermald gustamac-power-auto.service

# ---------- Serviços desnecessários num notebook pessoal ----------
for s in ModemManager.service cups-browsed.service \
         motd-news.timer e2scrub_reap.service; do
  systemctl disable "$s" 2>/dev/null || true
done
systemctl mask ModemManager.service 2>/dev/null || true

# ---------- Baloo: só nome de arquivo (a busca Spotlight continua rápida) ----------
mkdir -p /etc/xdg
cat > /etc/xdg/baloofilerc <<'EOF'
[Basic Settings]
Indexing-Enabled=true

[General]
only basic indexing=true
index hidden folders=false
exclude folders[$e]=$HOME/.cache/,$HOME/.local/share/Steam/,$HOME/.var/,$HOME/.local/share/gustamac/,$HOME/.local/share/waydroid/
EOF

# ---------- Snapshots automáticos antes de cada atualização (Timeshift) ----------
install -Dm755 /dev/stdin /usr/local/sbin/gustamac-snapshot <<'EOF'
#!/bin/bash
# Cria um ponto de restauração antes de instalar/atualizar pacotes.
# No máximo 1 por hora; guarda os 5 últimos. Nunca bloqueia a atualização se falhar.
grep -q boot=casper /proc/cmdline && exit 0      # pendrive live: não faz nada
command -v timeshift >/dev/null || exit 0
STAMP=/var/lib/gustamac/last-snapshot
mkdir -p /var/lib/gustamac /etc/timeshift
if [ -f "$STAMP" ] && [ $(( $(date +%s) - $(stat -c %Y "$STAMP") )) -lt 3600 ]; then exit 0; fi
if [ ! -s /etc/timeshift/timeshift.json ]; then
  uuid=$(findmnt -no UUID /)
  cat > /etc/timeshift/timeshift.json <<JSON
{
  "backup_device_uuid" : "$uuid",
  "parent_device_uuid" : "",
  "do_first_run" : "false",
  "btrfs_mode" : "false",
  "include_btrfs_home_for_backup" : "false",
  "include_btrfs_home_for_restore" : "false",
  "stop_cron_emails" : "true",
  "schedule_monthly" : "false",
  "schedule_weekly" : "true",
  "schedule_daily" : "true",
  "schedule_hourly" : "false",
  "schedule_boot" : "false",
  "count_monthly" : "2",
  "count_weekly" : "2",
  "count_daily" : "5",
  "count_hourly" : "6",
  "count_boot" : "5",
  "date_format" : "%d/%m/%Y %H:%M",
  "exclude" : [ "/home/**", "/root/**", "/var/lib/flatpak/**", "/var/cache/**" ],
  "exclude-apps" : []
}
JSON
fi
touch "$STAMP"
timeout 900 timeshift --create --comments "Antes da atualização $(date '+%d/%m %H:%M')" --tags D --scripted >/var/log/gustamac-snapshot.log 2>&1 || true
exit 0
EOF
cat > /etc/apt/apt.conf.d/80-gustamac-snapshot <<'EOF'
DPkg::Pre-Invoke { "/usr/local/sbin/gustamac-snapshot || true"; };
EOF

# Atualizações de segurança automáticas e silenciosas (com snapshot antes, pelo gancho acima)
apt-get install -y unattended-upgrades
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF
