#!/usr/bin/env bash
# Restaura tus ajustes en una instalación nueva de CachyOS (con Caelestia ya instalado).
# Pregunta antes de cada bloque. Cualquier archivo que sobrescriba se guarda como .bak
# Uso: git clone https://github.com/Ali-AN-DEV/dotfiles ~/dotfiles; and bash ~/dotfiles/restaurar.sh
set -uo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CONF="$REPO/rutas.conf"
ask() { read -rp "$1 [s/N] " r; [[ "$r" =~ ^[sSyY]$ ]]; }
bak() { [ -e "$1" ] && [ ! -L "$1" ] && mv -f "$1" "$1.bak" && echo "    (guardado $1.bak)"; return 0; }

if ask "1) ¿Instalar paquetes de los repos y del AUR?"; then
  # --needed salta lo que ya está. Si algún paquete ya no existe, quítalo de la lista y repite.
  sudo pacman -S --needed - < "$REPO/packages/pkglist-repo.txt"
  paru -S --needed - < "$REPO/packages/pkglist-aur.txt"
  [ -s "$REPO/packages/pipx.txt" ]     && xargs -r -n1 pipx install < "$REPO/packages/pipx.txt"
  [ -s "$REPO/packages/uv-tools.txt" ] && xargs -r -n1 uv tool install < "$REPO/packages/uv-tools.txt"
fi

if ask "2) ¿Restaurar archivos de configuración de HOME?"; then
  while read -r tipo ruta; do
    [[ -z "${tipo:-}" || "$tipo" == \#* ]] && continue
    src="$REPO/$ruta"; dst="$HOME/$ruta"
    case "$tipo" in
      link)
        [ -e "$src" ] || continue
        mkdir -p "$(dirname "$dst")"; bak "$dst"
        ln -sfn "$src" "$dst" && echo "  enlazado: $ruta" ;;
      copy)
        [ -e "$src" ] || continue
        mkdir -p "$(dirname "$dst")"; bak "$dst"
        cp -a "$src" "$dst" && echo "  copiado:  $ruta" ;;
    esac
  done < "$CONF"
  chmod 700 "$HOME/.ssh" 2>/dev/null; chmod 600 "$HOME/.ssh/config" 2>/dev/null
  echo "  Recuerda: las claves SSH privadas (~/.ssh/id_ed25519*) NO están en el repo; cópialas desde tu backup privado."
fi

if ask "3) ¿Restaurar archivos de sistema (/etc, necesita sudo)?"; then
  while read -r tipo ruta; do
    [[ "${tipo:-}" == system && -e "$REPO/system$ruta" ]] || continue
    sudo install -Dm644 "$REPO/system$ruta" "$ruta" && echo "  $ruta"
  done < "$CONF"
  sudo udevadm control --reload-rules && sudo udevadm trigger
fi

if ask "4) ¿Activar los servicios de usuario guardados?"; then
  xargs -r systemctl --user enable < "$REPO/packages/user-services.txt"
fi

if [ -d "$REPO/Wallpapers" ] && ask "5) ¿Copiar los fondos a ~/Pictures/Wallpapers?"; then
  mkdir -p "$HOME/Pictures/Wallpapers" && cp -n "$REPO"/Wallpapers/* "$HOME/Pictures/Wallpapers/"
fi

echo "Hecho. Cierra sesión y vuelve a entrar para que Hyprland/PipeWire carguen todo."
