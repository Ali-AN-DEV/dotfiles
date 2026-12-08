# dotfiles

configs de CachyOS + Hyprland + Caelestia.

## Guardar cambios
```fish
bash ~/dotfiles/backup.sh      # copia configs, paquetes y servicios al repo
git add -A; and git commit -m "backup"; and git push
```

## Añadir algo nuevo
Una línea en `rutas.conf` (ruta relativa a `~`, sin `~/`):
```
copy    .config/app/archivo      # config de HOME
system  /etc/ruta/archivo        # archivo de sistema
```
Servicios y paquetes se guardan solos.

¿No sabes qué archivo cambió? `find ~/.config -type f -newermt "-10 minutes"`

## Restaurar (instalación nueva)
```fish
git clone https://github.com/Ali-AN-DEV/dotfiles ~/dotfiles
bash ~/dotfiles/restaurar.sh   # pregunta paso a paso, guarda .bak de lo que pisa
```
Luego: copiar claves SSH privadas a mano y activar servicios de sistema (`packages/system-services.txt`).

## No está aquí
Claves SSH privadas · datos de apps (Brave Sync, sesiones, Obsidian, Steam) · el sistema (eso lo cubre Snapper).

> Repo público: nada de contraseñas ni tokens.