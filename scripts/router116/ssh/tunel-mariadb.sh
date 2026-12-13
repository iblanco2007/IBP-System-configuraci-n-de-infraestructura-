#!/bin/bash
# Túnel SSH hacia MariaDB de server-dmz (solo escucha en 127.0.0.1:3306).
# Se ejecuta en router116; el tráfico viaja cifrado y el 3306 nunca se expone.
# Uso: ./tunel-mariadb.sh [usuario_mariadb]
set -euo pipefail

USUARIO_DB="${1:-ivanb-mariadb}"

# Reenvío local 3306 -> server-dmz:127.0.0.1:3306 (alias de ~/.ssh/config)
ssh -f -N -L 3306:127.0.0.1:3306 server-dmz

ss -tlnp | grep 3306
nc -zv 127.0.0.1 3306

# Sesión con el cliente de MariaDB dentro de server-dmz
ssh -t server-dmz "mariadb -h 127.0.0.1 -P 3306 -u $USUARIO_DB -p"
