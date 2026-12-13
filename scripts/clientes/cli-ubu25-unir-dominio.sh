#!/bin/bash
# CLI-UBU25-IBM · Unión al dominio ad.ibp-system.com con realmd + SSSD + Kerberos
# Uso: sudo ./cli-ubu25-unir-dominio.sh
set -euo pipefail

DOMINIO=ad.ibp-system.com
OU="OU=Equipos,OU=Madrid,DC=ad,DC=ibp-system,DC=com"
ADMIN=admin.ti

apt-get update
apt-get install -y realmd sssd sssd-tools libnss-sss libpam-sss adcli \
                   samba-common-bin oddjob oddjob-mkhomedir packagekit krb5-user

hostnamectl set-hostname CLI-UBU25-IBM

# Comprobar la resolución del controlador (directo y vía BIND9)
dig @10.0.116.10 dc-dmz.$DOMINIO +short
dig @10.0.116.10 _ldap._tcp.dc._msdcs.$DOMINIO SRV +short

# Descubrimiento por registros SRV (prueba el reenvío condicional de BIND9)
realm discover $DOMINIO

# Unión: crea la cuenta de equipo en OU=Equipos (pide la contraseña)
realm join --user=$ADMIN --computer-ou="$OU" $DOMINIO

# Directorio personal automático al primer inicio de sesión
pam-auth-update --enable mkhomedir

realm list
id "ana.garcia@$DOMINIO"
echo "Prueba: su - ana.garcia@$DOMINIO   (con su no se crea caché de tickets; el login gráfico sí)"
