#!/bin/bash
# Instala y valida BIND9 en server-dmz con la configuración del repositorio.
# Uso: sudo ./instalar-bind.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

apt-get update
apt-get install -y bind9 bind9utils dnsutils

for f in named.conf.options named.conf.local db.ibp-system.com db.intranet.ibp-system.com db.10.0.116 db.10.116; do
    install -m 644 -o root -g bind "$DIR/$f" "/etc/bind/$f"
done

# Comprobación de sintaxis antes de reiniciar (metodología, cap. 2.3)
named-checkconf
named-checkzone ibp-system.com          /etc/bind/db.ibp-system.com
named-checkzone intranet.ibp-system.com /etc/bind/db.intranet.ibp-system.com
named-checkzone 116.0.10.in-addr.arpa   /etc/bind/db.10.0.116
named-checkzone 116.10.in-addr.arpa     /etc/bind/db.10.116

systemctl restart bind9
systemctl --no-pager status bind9
ss -4ntulp | grep ':53'
