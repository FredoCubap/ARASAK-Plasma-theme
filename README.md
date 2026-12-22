# Óptica — tema rojo sobre negro para KDE Plasma 6

Probado en Debian 13 con Plasma 6.3.6 (Wayland), pantalla de 1920×1080.

## Instalar
```bash
cd instalable
sha256sum -c SHA256SUMS
tar xzf optica-completo.tar.gz
./optica/instalar.sh            # --sin-dock para no tocar los paneles
sudo ./optica/sddm/instalar.sh  # inicio de sesión
```
Si la pantalla de acceso falla: `Ctrl+Alt+F3` y `sudo rm /etc/sddm.conf.d/zz-fredo-optica.conf`.

## Fuentes
| Carpeta | Contenido |
|---|---|
| `splash/` | Pantalla de carga |
| `sddm/` | Inicio de sesión |
| `fondo-animado/` | Anillo giratorio |
| `barra/` | Estilo de Plasma (marco e indicadores) |
| `iconos/`, `fredo-*.svg` | Iconos propios |

## Créditos
Basado en [SkynetRedBlack](https://github.com/kd0frg/SkynetRedBlack) de kd0frg (MIT, GPL-3.0 y LGPL-3.0).
El fondo incluye la marca Arasaka (Cyberpunk 2077, CD PROJEKT RED): obra de fan, sin afiliación.
