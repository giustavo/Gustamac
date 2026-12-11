# Apps já instalados: Firefox, Steam, Roblox (Sober), Claude
B=/tmp/gustamac/branding

if [ "${SKIP_FLATPAK:-0}" = "1" ]; then
  flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
else
  flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo
fi
# Steam, Roblox e Firefox NÃO vão na ISO (ela fica ~1,7 GB menor).
# Os ícones ficam na dock e o app se instala sozinho no primeiro clique.
mkapp() {  # id  nome  ícone  categorias  comentário
  cat > "/usr/share/applications/$1.desktop" <<D
[Desktop Entry]
Type=Application
Name=$2
Comment=$5
Exec=/usr/local/bin/gustamac-open-app $1 "$2" %U
Icon=$3
Categories=$4
Terminal=false
D
}
mkapp org.mozilla.firefox "Firefox" firefox "Network;WebBrowser;" "Navegador de internet"
mkapp com.valvesoftware.Steam "Steam" steam "Game;" "Loja e biblioteca de jogos"
mkapp org.vinegarhq.Sober "Roblox" roblox "Game;" "Jogue Roblox"
# Flathub do usuário também (instalação sem senha)
mkdir -p /etc/skel/.local/share/flatpak
cat > /etc/profile.d/gustamac-flathub-user.sh <<'D'
[ -n "$HOME" ] && [ ! -e "$HOME/.local/share/flatpak/repo/config" ] && \
  flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo >/dev/null 2>&1 || true
D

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

gtk-update-icon-cache -f -q /usr/share/icons/hicolor || true
