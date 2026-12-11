# .EXE e .APK INVISÍVEIS: duplo clique abre; nada roda em segundo plano sem uso
install -Dm755 /tmp/gustamac/rootfs/usr/local/sbin/gustamac-android-setup /usr/local/sbin/gustamac-android-setup

# ---------- Associação de arquivos ----------
cat > /usr/share/applications/gustamac-windows-app.desktop <<'D'
[Desktop Entry]
Type=Application
Name=Abrir programa do Windows
Exec=/usr/local/bin/gustamac-run-exe %f
Icon=application-x-ms-dos-executable
MimeType=application/x-ms-dos-executable;application/x-msdownload;application/vnd.microsoft.portable-executable;application/x-msi;application/x-ms-shortcut;application/x-wine-extension-msp;application/x-dosexec;
NoDisplay=true
Terminal=false
D
cat > /usr/share/applications/gustamac-android-app.desktop <<'D'
[Desktop Entry]
Type=Application
Name=Abrir app Android
Exec=/usr/local/bin/gustamac-run-apk %f
Icon=android-package-archive
MimeType=application/vnd.android.package-archive;
NoDisplay=true
Terminal=false
D
cat >> /usr/share/applications/mimeapps.list <<'D'
[Default Applications]
application/x-ms-dos-executable=gustamac-windows-app.desktop
application/x-msdownload=gustamac-windows-app.desktop
application/vnd.microsoft.portable-executable=gustamac-windows-app.desktop
application/x-msi=gustamac-windows-app.desktop
application/x-dosexec=gustamac-windows-app.desktop
application/vnd.android.package-archive=gustamac-android-app.desktop
D
cp /usr/share/applications/mimeapps.list /etc/xdg/mimeapps.list
update-desktop-database -q /usr/share/applications || true

# Esconde Wine/winetricks dos menus (o usuário nunca vê a camada de compatibilidade)
mkdir -p /usr/local/share/applications
for f in wine.desktop wine-*.desktop winetricks.desktop; do
  for src in /usr/share/applications/$f; do
    [ -f "$src" ] || continue
    grep -v '^NoDisplay=' "$src" | sed '/^\[Desktop Entry\]/a NoDisplay=true' > "/usr/local/share/applications/$(basename "$src")"
  done
done
# Dolphin: executáveis do Windows abrem direto, sem perguntar "executar ou abrir?"
mkdir -p /etc/xdg && cat >> /etc/xdg/kiorc <<'D'
[Executable scripts]
behaviourOnLaunch=open
D

# ---------- Polkit: o usuário logado liga/desliga o Android sem digitar senha ----------
mkdir -p /etc/polkit-1/rules.d
cat > /etc/polkit-1/rules.d/50-gustamac-android.rules <<'D'
polkit.addRule(function(action, subject) {
  if (action.id == "org.freedesktop.policykit.exec" &&
      action.lookup("program") == "/usr/local/sbin/gustamac-android-setup" &&
      subject.local && subject.active && subject.isInGroup("sudo")) {
    return polkit.Result.YES;
  }
});
D

# ---------- Serviço D-Bus sob demanda ----------
mkdir -p /usr/share/dbus-1/services
cat > /usr/share/dbus-1/services/org.gustamac.Compat.service <<'D'
[D-BUS Service]
Name=org.gustamac.Compat
Exec=/usr/local/bin/gustamac-compatd
D

# ---------- Waydroid (Android) — repositório oficial do projeto ----------
# Não existe no Ubuntu; usamos o repo oficial do Waydroid se ele já suportar esta versão.
if curl -fsSL --max-time 30 https://repo.waydro.id/waydroid.gpg -o /usr/share/keyrings/waydroid.gpg; then
  for suite in resolute questing plucky; do
    if curl -fsI --max-time 20 "https://repo.waydro.id/dists/$suite/Release" >/dev/null; then
      echo "deb [signed-by=/usr/share/keyrings/waydroid.gpg] https://repo.waydro.id/ $suite main" > /etc/apt/sources.list.d/waydroid.list
      apt-get update && apt-get install -y waydroid && break
      rm -f /etc/apt/sources.list.d/waydroid.list
    fi
  done
fi
if command -v waydroid >/dev/null; then
  # nunca liga sozinho no boot: só quando um .apk é aberto
  systemctl disable waydroid-container.service 2>/dev/null || true
  # esconde o app "Waydroid" do menu (fica invisível)
  for f in /usr/share/applications/Waydroid.desktop /usr/share/applications/waydroid*.desktop; do
    [ -f "$f" ] && grep -v '^NoDisplay=' "$f" | sed '/^\[Desktop Entry\]/a NoDisplay=true' > "/usr/local/share/applications/$(basename "$f")"
  done
  echo "Waydroid instalado"
else
  echo "AVISO: Waydroid indisponível para esta versão; .apk mostrará aviso amigável"
fi
