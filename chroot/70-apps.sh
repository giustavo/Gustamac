# Apps já instalados: Firefox, Steam, Roblox (Sober), Claude
B=/tmp/gustamac/branding

if [ "${SKIP_FLATPAK:-0}" = "1" ]; then
  flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
else
  flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo
fi
if [ "${SKIP_FLATPAK:-0}" != "1" ]; then
  for app in org.mozilla.firefox com.valvesoftware.Steam org.vinegarhq.Sober; do
    for try in 1 2 3; do
      flatpak install --system -y --noninteractive flathub "$app" && break
      echo "tentativa $try falhou para $app"; sleep 10
    done
  done
  # Steam e Roblox: GameMode e acesso a controles; tudo sandboxado
  flatpak override --system --talk-name=com.feralinteractive.GameMode com.valvesoftware.Steam || true
  flatpak override --system --talk-name=com.feralinteractive.GameMode org.vinegarhq.Sober || true
else
  echo "SKIP_FLATPAK=1: apps Flatpak não incluídos neste build de teste"
fi

# Claude como app (janela dedicada, ícone na dock)
install -Dm644 "$B/claude-app.svg" /usr/share/icons/hicolor/scalable/apps/gustamac-claude.svg
cat > /usr/share/applications/gustamac-claude.desktop <<'D'
[Desktop Entry]
Type=Application
Name=Claude
Comment=Assistente de IA da Anthropic
Exec=/usr/local/bin/gustamac-claude
Icon=gustamac-claude
Categories=Office;Utility;
StartupWMClass=gustamac-claude
Keywords=ia;ai;chat;assistente;claude;
D

# Roblox com nome amigável no Launchpad
if [ -f /var/lib/flatpak/exports/share/applications/org.vinegarhq.Sober.desktop ]; then
  mkdir -p /usr/local/share/applications
  sed -e 's/^Name=.*/Name=Roblox/' /var/lib/flatpak/exports/share/applications/org.vinegarhq.Sober.desktop \
    > /usr/local/share/applications/org.vinegarhq.Sober.desktop
fi
gtk-update-icon-cache -f -q /usr/share/icons/hicolor || true
