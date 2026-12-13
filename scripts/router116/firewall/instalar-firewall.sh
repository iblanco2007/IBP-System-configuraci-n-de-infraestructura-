#!/bin/bash
# Instala el cortafuegos en router116 y lo deja persistente con systemd.
# Uso: sudo ./instalar-firewall.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

install -m 700 -o root -g root "$DIR/firewall.rules"   /etc/systemd/system/firewall.rules
install -m 644 -o root -g root "$DIR/firewall.service" /etc/systemd/system/firewall.service

# Reenvío IPv4 persistente
echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-ip-forward.conf
sysctl --system >/dev/null

systemctl daemon-reload
systemctl enable --now firewall.service
systemctl restart firewall.service

echo "== Reglas cargadas =="
iptables -t nat -L PREROUTING -n -v --line-numbers
iptables -L FORWARD -n -v --line-numbers
