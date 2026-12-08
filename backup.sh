#!/usr/bin/env bash
# Guarda en el repo todo lo que lista rutas.conf + listas de paquetes y servicios.
# No sube nada: al final revisas con git y haces commit tú.
# Uso: bash ~/dotfiles/backup.sh
set -uo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CONF="$REPO/rutas.conf"
cd "$HOME" || exit 1

ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$1"; }

echo "Repo: $REPO"
echo "== Archivos"
while read -r tipo ruta; do
  [[ -z "${tipo:-}" || "$tipo" == \#* ]] && continue
  case "$tipo" in
    link)
      dest="$REPO/$ruta"
      if [ -L "$ruta" ] && [ "$(readlink -f "$ruta")" = "$(readlink -f "$dest")" ]; then
        ok "symlink correcto: $ruta"
      elif [ -f "$ruta" ] && [ ! -L "$ruta" ]; then
        # Una app reemplazó el symlink por un archivo normal: guardamos su contenido y re-enlazamos
        mkdir -p "$(dirname "$dest")"
        cp -a "$ruta" "$dest"
        ln -sfn "$dest" "$ruta"
        warn "el symlink se había roto, copiado y re-enlazado: $ruta"
      else
        warn "no existe en HOME: $ruta"
      fi
      ;;
    copy)
      if [ -e "$ruta" ]; then
        mkdir -p "$REPO/$(dirname "$ruta")"
        rm -rf "${REPO:?}/$ruta"
        cp -a "$ruta" "$REPO/$ruta"
        ok "copiado: $ruta"
      else
        warn "no existe: $ruta"
      fi
      ;;
    system)
      if [ -e "$ruta" ]; then
        mkdir -p "$REPO/system$(dirname "$ruta")"
        cp -a "$ruta" "$REPO/system$ruta"
        ok "sistema: $ruta"
      else
        warn "no existe: $ruta"
      fi
      ;;
  esac
done < "$CONF"

echo "== Paquetes y servicios"
mkdir -p "$REPO/packages"
pacman -Qqen > "$REPO/packages/pkglist-repo.txt" && ok "pkglist-repo.txt ($(wc -l < "$REPO/packages/pkglist-repo.txt"))"
pacman -Qqem > "$REPO/packages/pkglist-aur.txt"  && ok "pkglist-aur.txt ($(wc -l < "$REPO/packages/pkglist-aur.txt"))"
command -v pipx >/dev/null && pipx list --short 2>/dev/null | awk '{print $1}' > "$REPO/packages/pipx.txt" && ok "pipx.txt"
command -v uv   >/dev/null && uv tool list 2>/dev/null | grep -v '^-' | awk '{print $1}' > "$REPO/packages/uv-tools.txt" && ok "uv-tools.txt"
systemctl --user list-unit-files --state=enabled --no-legend 2>/dev/null | awk '{print $1}' > "$REPO/packages/user-services.txt" && ok "user-services.txt"
systemctl list-unit-files --state=enabled --no-legend 2>/dev/null | awk '{print $1}' > "$REPO/packages/system-services.txt" && ok "system-services.txt"

echo "== Comprobación de secretos (el repo es PÚBLICO)"
if grep -rIl -iE '(token|password|passwd|secret|api[_-]?key)["'\'' ]*[:=]' \
     --exclude-dir=.git --exclude-dir=Wallpapers --exclude=backup.sh --exclude=restaurar.sh "$REPO" 2>/dev/null; then
  warn "Revisa los archivos de arriba antes de hacer commit."
else
  ok "no se ven secretos obvios"
fi
find "$REPO" -path "$REPO/.git" -prune -o -name 'id_*' ! -name '*.pub' -print | grep -q . \
  && warn "¡Hay una clave SSH privada en el repo! No la subas."

echo
git -C "$REPO" status --short
echo
echo "Si todo está bien:  cd $REPO; and git add -A; and git commit -m 'backup'; and git push"
