# VISUAL: temas WhiteSur (GPL), vidro Better Blur DX com refração, identidade Gustamac
source /tmp/gustamac/config/gustamac.conf
B=/tmp/gustamac/branding
SRC=/usr/src/gustamac
mkdir -p "$SRC"

fetch() {  # repo  ref  destino
  rm -rf "$3"; git init -q "$3"
  git -C "$3" fetch -q --depth 1 "https://github.com/$1" "$2"
  git -C "$3" checkout -q FETCH_HEAD
}

# ---------------- WhiteSur (Plasma, Kvantum, Aurorae, cores) ----------------
fetch vinceliuice/WhiteSur-kde "$WHITESUR_KDE_REF" "$SRC/WhiteSur-kde"
(cd "$SRC/WhiteSur-kde" && ./install.sh)
# Sem papéis de parede de terceiros e sem layout de Latte: só identidade Gustamac
rm -rf /usr/share/wallpapers/WhiteSur*

fetch vinceliuice/WhiteSur-icon-theme "$WHITESUR_ICON_REF" "$SRC/WhiteSur-icon-theme"
(cd "$SRC/WhiteSur-icon-theme" && ./install.sh -d /usr/share/icons -a -b)

fetch vinceliuice/WhiteSur-cursors "$WHITESUR_CURSOR_REF" "$SRC/WhiteSur-cursors"
(cd "$SRC/WhiteSur-cursors" && ./install.sh)

fetch vinceliuice/WhiteSur-gtk-theme "$WHITESUR_GTK_REF" "$SRC/WhiteSur-gtk-theme"
# o instalador do tema GTK exige um "usuário"; no build somos root
(cd "$SRC/WhiteSur-gtk-theme" && USER=root SUDO_USER=root TERM=dumb ./install.sh -d /usr/share/themes -c light -c dark --round)

# ---------------- Logo Gustamac no lugar de qualquer logo de terceiros ----------------
install -Dm644 "$B/logo.svg" /usr/share/icons/hicolor/scalable/apps/gustamac-logo.svg
install -Dm644 "$B/logo-symbolic.svg" /usr/share/icons/hicolor/scalable/apps/gustamac-logo-symbolic.svg
for theme in /usr/share/icons/WhiteSur*; do
  [ -d "$theme" ] || continue
  # todo ícone "start-here" (menu do sistema) vira o logo Gustamac
  find "$theme" -name 'start-here*.svg' | while read -r f; do
    case "$f" in
      *symbolic*) if [[ "$theme" == *dark* ]]; then cp "$B/logo-symbolic.svg" "$f"; else cp "$B/logo-symbolic-dark.svg" "$f"; fi ;;
      *) cp "$B/logo.svg" "$f" ;;
    esac
  done
  # ícone simbólico do logo também dentro do tema (fica nítido na barra)
  for d in "$theme"/status/symbolic "$theme"/apps/symbolic; do
    [ -d "$d" ] || continue
    if [[ "$theme" == *dark* ]]; then cp "$B/logo-symbolic.svg" "$d/gustamac-logo-symbolic.svg"
    else cp "$B/logo-symbolic-dark.svg" "$d/gustamac-logo-symbolic.svg"; fi
  done
done
find /usr/share/icons -name 'distributor-logo*' -o -name 'ubuntu-logo*' | while read -r f; do
  case "$f" in *.svg) cp "$B/logo.svg" "$f";; esac; done
for d in /usr/share/icons/*/; do gtk-update-icon-cache -f -q "$d" 2>/dev/null || true; done

# ---------------- Papéis de parede (pacote Plasma com versão clara/escura automática) ----------------
WP=/usr/share/wallpapers/Gustamac-Aurora
mkdir -p "$WP/contents/images" "$WP/contents/images_dark"
rsvg-convert -w 3840 -h 2160 "$B/wallpapers/aurora-dia.svg"   -o "$WP/contents/images/3840x2160.png"
rsvg-convert -w 3840 -h 2160 "$B/wallpapers/aurora-noite.svg" -o "$WP/contents/images_dark/3840x2160.png"
rsvg-convert -w 1920 -h 1080 "$B/wallpapers/aurora-noite.svg" -o "$WP/contents/screenshot.png"
cat > "$WP/metadata.json" <<'EOF'
{ "KPlugin": { "Id": "Gustamac-Aurora", "Name": "Aurora (Gustamac)", "License": "CC-BY-SA-4.0",
  "Authors": [ { "Name": "Gustamac" } ] } }
EOF
WL=/usr/share/wallpapers/Gustamac-Lagoa
mkdir -p "$WL/contents/images"
rsvg-convert -w 3840 -h 2160 "$B/wallpapers/lagoa.svg" -o "$WL/contents/images/3840x2160.png"
cp "$WL/contents/images/3840x2160.png" "$WL/contents/screenshot.png"
echo '{ "KPlugin": { "Id": "Gustamac-Lagoa", "Name": "Lagoa (Gustamac)", "License": "CC-BY-SA-4.0", "Authors": [ { "Name": "Gustamac" } ] } }' > "$WL/metadata.json"

# ---------------- Temas globais Gustamac (claro/escuro) ----------------
for v in light dark; do
  LF=/usr/share/plasma/look-and-feel/org.gustamac.glass.$v
  rm -rf "$LF"; mkdir -p "$LF/contents"
  cp "$B/look-and-feel/$v/metadata.json" "$LF/"
  cp "$B/look-and-feel/$v/defaults" "$LF/contents/"
  cp -r "$B/look-and-feel/contents/layouts" "$LF/contents/"
  # splash e tela de sair: herdados do WhiteSur Liquid, com o logo trocado
  WS=/usr/share/plasma/look-and-feel/com.github.vinceliuice.WhiteSurLiquid/contents
  [ -d "$WS/splash" ] && cp -r "$WS/splash" "$LF/contents/" && cp "$B/logo.svg" "$LF/contents/splash/images/logo.svg"
  [ -d "$WS/logout" ] && cp -r "$WS/logout" "$LF/contents/"
  [ -f "$LF/contents/splash/images/background.png" ] && \
    rsvg-convert -w 1920 -h 1080 "$B/wallpapers/aurora-noite.svg" -o "$LF/contents/splash/images/background.png"
  mkdir -p "$LF/contents/previews"
  rsvg-convert -w 960 -h 540 "$B/wallpapers/aurora-$([ $v = light ] && echo dia || echo noite).svg" -o "$LF/contents/previews/preview.png"
  cp "$LF/contents/previews/preview.png" "$LF/contents/previews/fullscreenpreview.jpg"
done

# ---------------- Kvantum "GustamacGlass": WhiteSur mais translúcido + desfoque ----------------
for pair in "WhiteSur:GustamacGlass" "WhiteSurDark:GustamacGlassDark"; do
  from=${pair%%:*}; to=${pair##*:}
  srcdir=/usr/share/Kvantum/WhiteSur
  [ -f "$srcdir/$from.kvconfig" ] || continue
  mkdir -p "/usr/share/Kvantum/$to"
  cp "$srcdir/$from.kvconfig" "/usr/share/Kvantum/$to/$to.kvconfig"
  cp "$srcdir/$from.svg" "/usr/share/Kvantum/$to/$to.svg"
  sed -i -e 's/^translucent_windows=.*/translucent_windows=true/' \
         -e 's/^blurring=.*/blurring=true/' \
         -e 's/^popup_blurring=.*/popup_blurring=true/' \
         -e 's/^reduce_window_opacity=.*/reduce_window_opacity=12/' \
         -e 's/^reduce_menu_opacity=.*/reduce_menu_opacity=18/' \
         -e 's/^composite=.*/composite=true/' "/usr/share/Kvantum/$to/$to.kvconfig"
  grep -q '^reduce_window_opacity' "/usr/share/Kvantum/$to/$to.kvconfig" || \
    sed -i '/^\[%General\]/a reduce_window_opacity=12\nreduce_menu_opacity=18\ntranslucent_windows=true\nblurring=true\npopup_blurring=true' "/usr/share/Kvantum/$to/$to.kvconfig"
done

# ---------------- Better Blur DX: vidro com refração nas bordas (Liquid Glass) ----------------
fetch xarblu/kwin-effects-better-blur-dx "$BETTER_BLUR_REF" "$SRC/better-blur-dx"
install -Dm644 /tmp/gustamac/config/glass-build-deps.list /usr/share/gustamac/glass-build-deps.list
install -Dm755 /dev/stdin /usr/local/sbin/gustamac-rebuild-glass <<'EOF'
#!/bin/bash
# Recompila o efeito de vidro para a versão exata do KWin.
# As ferramentas de compilação são baixadas só agora e apagadas no fim (sistema leve).
# Se falhar, fica o desfoque padrão do KDE: nada quebra.
SRC=/usr/src/gustamac/better-blur-dx
KV=$(dpkg-query -W -f='${Version}' kwin-wayland 2>/dev/null || echo none)
STAMP=/var/lib/gustamac/glass-built-for
mkdir -p /var/lib/gustamac
[ "$(cat $STAMP 2>/dev/null)" = "$KV" ] && [ "$1" != "--force" ] && exit 0
exec 9>/var/lib/gustamac/glass.lock; flock 9
mapfile -t DEPS < <(grep -v '^#' /usr/share/gustamac/glass-build-deps.list | sed '/^$/d')
NEW=(); for d in "${DEPS[@]}"; do dpkg -s "$d" >/dev/null 2>&1 || NEW+=("$d"); done
export DEBIAN_FRONTEND=noninteractive
LOG=/var/log/gustamac-glass.log
[ ${#NEW[@]} -gt 0 ] && apt-get install -y "${NEW[@]}" >$LOG 2>&1
rm -rf "$SRC/build"; mkdir -p "$SRC/build"; cd "$SRC/build"
if cmake .. -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release >>$LOG 2>&1 \
   && make -j"$(nproc)" >>$LOG 2>&1 && make install >>$LOG 2>&1; then
  echo "$KV" > $STAMP; rm -f /var/lib/gustamac/glass-disabled
else
  touch /var/lib/gustamac/glass-disabled
fi
cd /; rm -rf "$SRC/build"
if [ ${#NEW[@]} -gt 0 ]; then
  # só remove o que nenhum outro programa usa (seguro)
  apt-mark auto "${NEW[@]}" >/dev/null 2>&1
  apt-get autoremove -y --purge >>$LOG 2>&1
fi
exit 0
EOF
/usr/local/sbin/gustamac-rebuild-glass --force
[ -f /var/lib/gustamac/glass-disabled ] && echo "AVISO: Better Blur DX não compilou; usando blur padrão" || echo "Better Blur DX OK"
# Após atualizações: o apt só agenda; o serviço roda quando o apt terminar (não trava o apt)
cat > /etc/systemd/system/gustamac-rebuild-glass.service <<'EOF'
[Unit]
Description=Gustamac: recompilar efeito de vidro após atualização do KDE
After=network-online.target
[Service]
Type=oneshot
ExecStartPre=/bin/sh -c 'while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; do sleep 5; done'
ExecStart=/usr/local/sbin/gustamac-rebuild-glass
Nice=15
EOF
cat > /etc/apt/apt.conf.d/85-gustamac-glass <<'EOF'
DPkg::Post-Invoke { "if [ -d /run/systemd/system ] && [ \"$(dpkg-query -W -f='${Version}' kwin-wayland 2>/dev/null)\" != \"$(cat /var/lib/gustamac/glass-built-for 2>/dev/null)\" ]; then systemctl start --no-block gustamac-rebuild-glass.service; fi || true"; };
EOF

# ---------------- Fonte Inter como padrão do sistema ----------------
cat > /etc/fonts/local.conf <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig>
  <alias><family>sans-serif</family><prefer><family>Inter</family><family>Noto Sans</family></prefer></alias>
  <alias><family>system-ui</family><prefer><family>Inter</family></prefer></alias>
  <alias><family>monospace</family><prefer><family>JetBrains Mono</family></prefer></alias>
  <match target="font"><edit name="hintstyle" mode="assign"><const>hintslight</const></edit>
    <edit name="rgba" mode="assign"><const>rgb</const></edit><edit name="lcdfilter" mode="assign"><const>lcddefault</const></edit></match>
</fontconfig>
EOF
fc-cache -f >/dev/null

# ---------------- Plymouth (tela de boot) ----------------
PT=/usr/share/plymouth/themes/gustamac
mkdir -p "$PT"
cp "$B/plymouth/gustamac/gustamac.plymouth" "$B/plymouth/gustamac/gustamac.script" "$PT/"
rsvg-convert -w 512 "$B/logo.svg" -o "$PT/logo.png"
for f in glow track fill; do rsvg-convert "$B/plymouth/gustamac/$f.svg" -o "$PT/$f.png"; done
rsvg-convert -w 1920 -h 1080 "$B/wallpapers/aurora-noite.svg" -o "$PT/background.png"
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth "$PT/gustamac.plymouth" 200
update-alternatives --set default.plymouth "$PT/gustamac.plymouth"

# ---------------- SDDM (tela de login de vidro) ----------------
SD=/usr/share/sddm/themes/gustamac
rm -rf "$SD"
if [ -d "$SRC/WhiteSur-kde/sddm/WhiteSur-6.2" ]; then
  cp -r "$SRC/WhiteSur-kde/sddm/WhiteSur-6.2" "$SD"
  rsvg-convert -w 1920 -h 1080 "$B/wallpapers/aurora-noite.svg" -o "$SD/background.jpeg.png"
  mv "$SD/background.jpeg.png" "$SD/background.png"
  cp "$B/logo.svg" "$SD/default-logo.svg"
  sed -i -e 's/^background=.*/background=background.png/' -e 's/^showlogo=.*/showlogo=shown/' \
         -e 's/^color=.*/color=#6A5BFF/' -e 's/^logo=.*/logo=default-logo.svg/' "$SD/theme.conf"
  rm -f "$SD/theme.conf.user"
  sed -i 's/^Name=.*/Name=Gustamac/' "$SD/metadata.desktop"
else
  cp -r /usr/share/sddm/themes/breeze "$SD"
  rsvg-convert -w 1920 -h 1080 "$B/wallpapers/aurora-noite.svg" -o "$SD/background.png"
  printf '[General]\nbackground=background.png\n' > "$SD/theme.conf.user"
fi
mkdir -p /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-gustamac.conf <<'EOF'
[General]
DisplayServer=wayland
GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell
InputMethod=

[Theme]
Current=gustamac
CursorTheme=WhiteSur-cursors
Font=Inter,11

[Wayland]
CompositorCommand=kwin_wayland --drm --no-lockscreen --no-global-shortcuts --locale1
EOF
