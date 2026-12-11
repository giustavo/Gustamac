# Hardware do Lenovo IdeaPad S145 (i3-8130U, UHD 620, Intel AC 3165, BT Intel 8087:0a2a)
# Tudo Intel = drivers já no kernel; aqui entram ajustes finos de estabilidade.

# --- Wi-Fi Intel AC 3165 (iwlwifi): evita quedas e lentidão conhecidas do chip ---
cat > /etc/modprobe.d/gustamac-iwlwifi.conf <<'EOF'
# Agregação TX desativada só no 2.4 GHz problemático do 3165/7265 (corrige quedas)
options iwlwifi 11n_disable=8
# Esquema de energia "balanceado" do firmware (1=ativo, 2=balanceado)
options iwlmvm power_scheme=2
EOF
mkdir -p /etc/NetworkManager/conf.d
cat > /etc/NetworkManager/conf.d/10-gustamac-wifi.conf <<'EOF'
[connection]
# economia de energia do Wi-Fi desligada = sem engasgos e quedas
wifi.powersave = 2

[device]
wifi.backend = wpa_supplicant
wifi.scan-rand-mac-address = yes
EOF

# --- Vídeo Intel UHD 620 (Kaby Lake R) ---
cat > /etc/modprobe.d/gustamac-i915.conf <<'EOF'
# Carrega o firmware HuC: melhora a aceleração de vídeo (iHD)
options i915 enable_guc=2
EOF
mkdir -p /etc/environment.d
echo 'LIBVA_DRIVER_NAME=iHD' > /etc/environment.d/90-gustamac-video.conf
echo 'LIBVA_DRIVER_NAME=iHD' >> /etc/environment

# --- Áudio: Intel HDA (codec interno + HDMI). O kernel escolhe HDA ou SOF sozinho;
#     firmware SOF já está instalado caso o notebook tenha microfone digital (DMIC).
cat > /etc/modprobe.d/gustamac-audio.conf <<'EOF'
# Evita estalos ao entrar em economia de energia
options snd_hda_intel power_save=10 power_save_controller=Y
EOF
mkdir -p /etc/wireplumber/wireplumber.conf.d
cat > /etc/wireplumber/wireplumber.conf.d/50-gustamac-bluetooth.conf <<'EOF'
# Fones/caixas Bluetooth: codecs de alta qualidade e troca automática para o microfone
monitor.bluez.properties = {
  bluez5.enable-sbc-xq = true
  bluez5.enable-msbc = true
  bluez5.enable-hw-volume = true
  bluez5.roles = [ a2dp_sink a2dp_source bap_sink bap_source hsp_hs hfp_hf hfp_ag ]
  bluez5.codecs = [ sbc sbc_xq aac ldac aptx aptx_hd opus_05 ]
}
wireplumber.settings = {
  bluetooth.autoswitch-to-headset-profile = true
}
EOF

# --- Bluetooth Intel: liga sozinho, reconecta fones, mostra bateria do fone ---
sed -i 's/^#\?AutoEnable=.*/AutoEnable=true/' /etc/bluetooth/main.conf
grep -q '^\[General\]' /etc/bluetooth/main.conf && \
  sed -i '/^\[General\]/a Experimental = true\nFastConnectable = true' /etc/bluetooth/main.conf
systemctl enable bluetooth

# --- Tampa: suspender ao fechar (na bateria e na tomada) ---
mkdir -p /etc/systemd/logind.conf.d
cat > /etc/systemd/logind.conf.d/10-gustamac-lid.conf <<'EOF'
[Login]
HandleLidSwitch=suspend
HandleLidSwitchExternalPower=suspend
HandleLidSwitchDocked=ignore
EOF

# --- Teclas de função Lenovo: módulo ideapad_laptop (Fn, Wi-Fi, conservação de bateria) ---
echo ideapad_laptop > /etc/modules-load.d/gustamac-ideapad.conf

# --- Leitor de cartão Realtek (rtsx) e webcam UVC já são suportados pelo kernel ---
systemctl enable NetworkManager fwupd-refresh.timer 2>/dev/null || true
