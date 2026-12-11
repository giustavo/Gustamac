# Base: repositórios oficiais do Ubuntu (sem misturar), idioma, identidade do sistema
source /tmp/gustamac/config/gustamac.conf

cat > /etc/apt/sources.list.d/ubuntu.sources <<EOF
Types: deb
URIs: $UBUNTU_MIRROR
Suites: $UBUNTU_SUITE $UBUNTU_SUITE-updates $UBUNTU_SUITE-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: http://security.ubuntu.com/ubuntu
Suites: $UBUNTU_SUITE-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
EOF
rm -f /etc/apt/sources.list

# Sem Snap: bloqueia a volta do snapd por dependência
cat > /etc/apt/preferences.d/no-snap.pref <<'EOF'
Package: snapd firefox thunderbird chromium-browser
Pin: release a=*
Pin-Priority: -10
EOF

cat > /etc/apt/apt.conf.d/90gustamac <<'EOF'
APT::Install-Suggests "false";
Acquire::Retries "5";
EOF

# Sem manuais/documentação (mantém licenças): sistema menor, nenhum recurso perdido
cat > /etc/dpkg/dpkg.cfg.d/90-gustamac-nodoc <<'EOF'
path-exclude=/usr/share/doc/*
path-include=/usr/share/doc/*/copyright
path-exclude=/usr/share/man/*
path-exclude=/usr/share/info/*
path-exclude=/usr/share/gtk-doc/*
path-exclude=/usr/share/help/*/*
path-include=/usr/share/help/pt_BR/*
path-include=/usr/share/help/C/*
EOF
# Firmwares de placas de vídeo AMD/NVIDIA fora (o vídeo Intel continua completo)
cat > /etc/dpkg/dpkg.cfg.d/91-gustamac-firmware <<'EOF'
path-exclude=/usr/lib/firmware/amdgpu/*
path-exclude=/usr/lib/firmware/radeon/*
path-exclude=/usr/lib/firmware/nvidia/*
EOF

dpkg --add-architecture i386        # necessário para Wine 32-bit e Steam
apt-get update
apt-get -y dist-upgrade

apt-get install -y locales tzdata
sed -i "s/^# *\($DEFAULT_LOCALE\)/\1/; s/^# *\(en_US.UTF-8\)/\1/" /etc/locale.gen
locale-gen
update-locale LANG="$DEFAULT_LOCALE" LANGUAGE="pt_BR:pt:en"
ln -sf "/usr/share/zoneinfo/$DEFAULT_TIMEZONE" /etc/localtime
echo "$DEFAULT_TIMEZONE" > /etc/timezone

echo "$DISTRO_ID" > /etc/hostname
cat > /etc/hosts <<EOF
127.0.0.1 localhost
127.0.1.1 $DISTRO_ID
::1 localhost ip6-localhost ip6-loopback
EOF

cat > /etc/default/keyboard <<EOF
XKBMODEL="abnt2"
XKBLAYOUT="$DEFAULT_KEYMAP"
XKBVARIANT=""
XKBOPTIONS=""
BACKSPACE="guess"
EOF
