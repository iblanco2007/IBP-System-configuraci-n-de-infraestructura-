#!/bin/bash
# Verificación rápida de requisitos V01, V02, V06, V08, V10 y V11 desde un
# cliente Linux de la LAN (CLI-UBU25-IBM). Los demás se comprueban en su
# máquina (Windows, router116, Oracle). Ver capítulo 20 de la memoria.
DNS=10.0.116.1

ok()  { echo "  [OK]    $1"; }
ko()  { echo "  [FALLO] $1"; }
chk() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else ko "$1"; fi; }

echo "V01 · Resolución DNS interna"
chk "bastion116.ibp-system.com responde"            "dig @$DNS bastion116.ibp-system.com +short | grep -q 10.0.116.253"
chk "respuesta autoritativa (flag aa)"              "dig @$DNS ibp-system.com SOA | grep -q 'flags:.* aa'"
chk "MX de intranet.ibp-system.com"                 "dig @$DNS MX intranet.ibp-system.com +short | grep -q smtp"
chk "inversa 10.0.116.253"                          "dig @$DNS -x 10.0.116.253 +short | grep -q bastion116"
chk "SRV de AD vía reenvío condicional"             "dig @$DNS _ldap._tcp.dc._msdcs.ad.ibp-system.com SRV +short | grep -q dc-dmz"

echo "V02 · Asignación DHCP"
chk "puerta de enlace 10.116.0.1"                   "ip route | grep -q 'default via 10.116.0.1'"
chk "DNS 10.0.116.1 recibido"                       "resolvectl dns | grep -q 10.0.116.1"

echo "V06 · Web segura"
chk "80 redirige a HTTPS (301)"                     "curl -s -o /dev/null -w '%{http_code}' http://10.1.150.116/ | grep -q 301"
chk "TLS en 443"                                    "curl -sk -o /dev/null -w '%{http_code}' https://10.1.150.116/ | grep -qE '200|30[12]'"
chk "intranet pide credenciales (401)"              "curl -s -o /dev/null -w '%{http_code}' http://10.1.150.116:8080/ | grep -q 401"

echo "V10 · Salida a Internet (NAT)"
chk "ping a 8.8.8.8"                                "ping -c 2 -W 2 8.8.8.8"

echo
echo "V08 (desde server-dmz): ping -c 3 10.116.109.50   -> debe dar 100 % de pérdida"
echo "V11 (en router116):     sudo reboot; sudo iptables -L -n | head   -> reglas cargadas"
