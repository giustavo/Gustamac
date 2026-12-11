# Instala todos os pacotes da lista (só repositórios oficiais)
mapfile -t PKGS < <(grep -v '^\s*#' /tmp/gustamac/config/packages.list | sed '/^\s*$/d')
apt-get install -y "${PKGS[@]}"
# 32-bit para Wine/Steam (drivers Intel Mesa 32-bit)
apt-get install -y wine32:i386 libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386 libvulkan1:i386

# Garante que snap e lixo do Ubuntu não entraram
apt-get purge -y snapd ubuntu-advantage-tools ubuntu-pro-client apport whoopsie kerneloops popularity-contest 2>/dev/null || true
apt-get autoremove -y --purge
