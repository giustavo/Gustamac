# Comportamento estilo macOS: padrões do sistema (valem para todo usuário novo e para o live)
source /tmp/gustamac/config/gustamac.conf
X=/etc/xdg
mkdir -p $X /etc/skel/.config

# ---------- Tema global, fontes, ícones ----------
cat > $X/kdeglobals <<'EOF'
[KDE]
LookAndFeelPackage=org.gustamac.glass.light
widgetStyle=kvantum
AnimationDurationFactor=0.85
SingleClick=false

[General]
ColorScheme=WhiteSurLiquid
font=Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
menuFont=Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
toolBarFont=Inter,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
smallestReadableFont=Inter,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
fixed=JetBrains Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1
TerminalApplication=konsole
BrowserApplication=org.mozilla.firefox.desktop

[Icons]
Theme=WhiteSur

[WM]
activeFont=Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1
EOF

cat > $X/kcminputrc <<'EOF'
[Mouse]
cursorTheme=WhiteSur-cursors
cursorSize=24

[Keyboard]
NumLock=2
RepeatDelay=400
RepeatRate=30
EOF

cat > $X/ksplashrc <<'EOF'
[KSplash]
Engine=KSplashQML
Theme=org.gustamac.glass.light
EOF

cat > $X/plasmarc <<'EOF'
[Theme]
name=WhiteSurLiquid
EOF

# ---------- KWin: vidro, gênio, semáforo à esquerda, cantos e animações ----------
cat > $X/kwinrc <<'EOF'
[Plugins]
better_blur_dxEnabled=true
blurEnabled=false
contrastEnabled=true
magiclampEnabled=true
squashEnabled=false
minimizeanimationEnabled=false
scaleEnabled=true
glideEnabled=false
fadingpopupsEnabled=true
slidingpopupsEnabled=true
overviewEnabled=true
wobblywindowsEnabled=false
dimscreenEnabled=true
shakecursorEnabled=true
gustamac-android-idleEnabled=true

[Effect-better-blur-dx]
BlurStrength=12
NoiseStrength=2
Brightness=105
Saturation=170
Contrast=100
CornerRadius=14
BlurMatching=true
BlurNonMatching=false
BlurDecorations=true
BlurMenus=true
BlurDocks=true
WindowClasses=org.kde.dolphin\norg.kde.konsole\nsystemsettings\norg.kde.kwrite\nkdialog\nkrunner\norg.kde.ark
RefractionStrength=12
RefractionMode=1
RefractionEdgeSize=18
RefractionNormalPow=2
RefractionCornerRadius=14
RefractionRGBFringing=1
BlurCacheRateLimit=33

[Effect-blur]
BlurStrength=10
NoiseStrength=2

[Effect-magiclamp]
AnimationDuration=300

[Effect-overview]
BorderActivate=9
TouchBorderActivate=9

[org.kde.kdecoration2]
ButtonsOnLeft=XIA
ButtonsOnRight=
library=org.kde.kwin.aurorae
theme=__aurorae__svg__WhiteSurLiquid
BorderSize=None
BorderSizeAuto=false

[Windows]
FocusPolicy=ClickToFocus
ElectricBorderMaximize=true
ElectricBorderTiling=true

[ElectricBorders]
TopLeft=None

[TabBox]
LayoutName=thumbnail_grid

[Desktops]
Number=1
Rows=1

[Compositing]
AllowTearing=true

[Script-gustamac-android-idle]
EOF

# ---------- Atalhos estilo Mac (Meta = tecla Windows = ⌘) ----------
cat > $X/kglobalshortcutsrc <<'EOF'
[services][org.kde.krunner.desktop]
_launch=Ctrl+Space\tMeta+Space\tAlt+Space\tSearch

[services][org.kde.spectacle.desktop]
FullScreenScreenShot=Meta+Shift+3\tShift+Print
RectangularRegionScreenShot=Meta+Shift+4\tMeta+Shift+S
_launch=Meta+Shift+5\tPrint

[services][org.kde.dolphin.desktop]
_launch=Meta+E

[services][org.kde.konsole.desktop]
_launch=Ctrl+Alt+T

[services][systemsettings.desktop]
_launch=Meta+,

[kwin]
Overview=Meta+Up\tMeta+W\tLaunch (C)
Window Close=Meta+Q\tAlt+F4
Window Minimize=Meta+M\tMeta+H
Walk Through Windows=Meta+Tab\tAlt+Tab
Walk Through Windows (Reverse)=Meta+Shift+Tab\tAlt+Shift+Tab
Walk Through Windows of Current Application=Meta+`\tAlt+`
Window Fullscreen=Meta+Ctrl+F
Show Desktop=Meta+F11\tMeta+D
ExposeAll=Meta+Down\tCtrl+F10
Switch One Desktop to the Left=Meta+Ctrl+Left
Switch One Desktop to the Right=Meta+Ctrl+Right

[ksmserver]
Lock Session=Meta+Ctrl+Q\tMeta+L\tScreensaver
EOF

# ---------- Dolphin com cara de Finder ----------
cat > $X/dolphinrc <<'EOF'
[General]
ShowFullPath=false
ShowStatusBar=false
RememberOpenedTabs=false
UseTabForSwitchingSplitView=true
GlobalViewProps=true

[MainWindow]
MenuBar=Disabled
ToolBarsMovable=Disabled

[PlacesPanel]
IconSize=16

[IconsMode]
IconSize=64
PreviewSize=64
TextWidthIndex=1

[DetailsMode]
PreviewSize=16
EOF

# ---------- Discover: abrir já mostrando o Flathub como "App Store" ----------
flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
cat > $X/discoverrc <<'EOF'
[ResourcesModel]
currentApplicationBackend=flatpak-backend
EOF

# ---------- Krunner central (Spotlight) ----------
cat > $X/krunnerrc <<'EOF'
[General]
FreeFloating=true
ActivityAware=false
historyBehavior=ImmediateCompletion

[Plugins]
baloosearchEnabled=true
appstreamEnabled=true
webshortcutsEnabled=true
calculatorEnabled=true
unitconverterEnabled=true
EOF

# ---------- Kvantum e GTK (o sincronizador troca claro/escuro sozinho) ----------
mkdir -p /etc/skel/.config/Kvantum /etc/skel/.config/gtk-3.0 /etc/skel/.config/gtk-4.0
printf '[General]\ntheme=GustamacGlass\n' > /etc/skel/.config/Kvantum/kvantum.kvconfig
cat > /etc/skel/.config/gtk-3.0/settings.ini <<'EOF'
[Settings]
gtk-theme-name=WhiteSur-Light
gtk-icon-theme-name=WhiteSur
gtk-cursor-theme-name=WhiteSur-cursors
gtk-font-name=Inter 10
gtk-decoration-layout=close,minimize,maximize:
gtk-application-prefer-dark-theme=false
gtk-modules=appmenu-gtk-module
EOF
cp /etc/skel/.config/gtk-3.0/settings.ini /etc/skel/.config/gtk-4.0/settings.ini
sed -i '/gtk-modules/d' /etc/skel/.config/gtk-4.0/settings.ini

# ---------- Serviços de usuário Gustamac (tema automático, efeitos adaptativos, touchpad) ----------
install -d /etc/xdg/autostart /usr/lib/systemd/user
cp /tmp/gustamac/rootfs/usr/local/bin/* /usr/local/bin/
chmod 755 /usr/local/bin/gustamac-*
cp /tmp/gustamac/rootfs/usr/lib/systemd/user/* /usr/lib/systemd/user/
systemctl --global enable gustamac-auto-theme.timer gustamac-auto-theme.service gustamac-adaptive-fx.service
cat > /etc/xdg/autostart/gustamac-first-login.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Gustamac primeiro login
Exec=/usr/local/bin/gustamac-first-login
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
NoDisplay=true
EOF

# Flatpak usa os mesmos temas (aparência igual em Steam, Firefox etc.)
flatpak override --system --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro \
  --filesystem=/usr/share/themes:ro --filesystem=/usr/share/icons:ro --env=GTK_THEME= 2>/dev/null || true

# Script KWin que desliga o Android quando o último app Android fecha
mkdir -p /usr/share/kwin/scripts
cp -r /tmp/gustamac/rootfs/usr/share/kwin/scripts/gustamac-android-idle /usr/share/kwin/scripts/

# ---------- Launchpad: o Ubuntu não traz o alias "kickerdash" (grade de apps em tela cheia) ----------
mkdir -p /usr/share/plasma/plasmoids/org.kde.plasma.kickerdash
cat > /usr/share/plasma/plasmoids/org.kde.plasma.kickerdash/metadata.json <<'J'
{
  "KPackageStructure": "Plasma/Applet",
  "KPlugin": {
    "Category": "Application Launchers",
    "Description": "Grade de apps em tela cheia (Launchpad)",
    "Icon": "view-app-grid-symbolic",
    "Id": "org.kde.plasma.kickerdash",
    "License": "GPL-2.0+",
    "Name": "Launchpad"
  },
  "X-Plasma-API-Minimum-Version": "6.0",
  "X-Plasma-Provides": [ "org.kde.plasma.launchermenu" ],
  "X-Plasma-RootPath": "org.kde.plasma.kicker"
}
J

# ---------- Tela de bloqueio com o papel de parede Gustamac ----------
cat > /etc/xdg/kscreenlockerrc <<'K'
[Greeter]
WallpaperPlugin=org.kde.image

[Greeter][Wallpaper][org.kde.image][General]
Image=file:///usr/share/wallpapers/Gustamac-Aurora/
PreviewImage=file:///usr/share/wallpapers/Gustamac-Aurora/contents/screenshot.png
K

# Mensagens de boas-vindas do terminal com cara de Ubuntu: fora
chmod -x /etc/update-motd.d/10-help-text /etc/update-motd.d/50-motd-news /etc/update-motd.d/91-contract-ua-esm-status 2>/dev/null || true
