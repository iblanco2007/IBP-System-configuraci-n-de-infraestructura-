#!/bin/bash
# Aplica el bastionado SSH (PIM 16) en router116 o server-dmz.
# IMPORTANTE: copia antes tu clave pública a ~/.ssh/authorized_keys de ivanb,
# o perderás el acceso al desactivar las contraseñas.
# Uso: sudo ./bastionar-ssh.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -s /home/ivanb/.ssh/authorized_keys ]; then
    echo "ERROR: /home/ivanb/.ssh/authorized_keys está vacío. Copia primero la clave pública." >&2
    exit 1
fi

install -m 644 "$DIR/00-bastionado.conf"  /etc/ssh/sshd_config.d/00-bastionado.conf
install -m 644 "$DIR/banner_corporativo" /etc/ssh/banner_corporativo

sshd -t                       # comprobar sintaxis antes de reiniciar
systemctl restart ssh

ss -tlnp | grep 22022
echo "SSH escuchando en 22022. No cierres esta sesión hasta probar otra conexión."
