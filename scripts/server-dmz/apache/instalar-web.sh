#!/bin/bash
# Despliega Apache + PHP con la web comercial (HTTPS) y la intranet (8080).
# Uso: sudo ./instalar-web.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

apt-get update
apt-get install -y apache2 php libapache2-mod-php openssl

# Estructura de directorios (figura 88)
mkdir -p /var/www/website/{html/saludo,log} /var/www/intranet/{html,log} /var/www/_default_/html /var/icons

# Certificado autofirmado para la web comercial
if [ ! -f /etc/ssl/certs/website.crt ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/ssl/private/website.key \
        -out /etc/ssl/certs/website.crt \
        -subj "/C=ES/ST=Madrid/L=Madrid/O=IBP System S.L./CN=ibp-system.com"
fi

install -m 644 "$DIR/website.conf"      /etc/apache2/sites-available/website.conf
install -m 644 "$DIR/intranet.conf"     /etc/apache2/sites-available/intranet.conf
install -m 644 "$DIR/intranet.htaccess" /var/www/intranet/html/.htaccess

grep -q '^Listen 8080' /etc/apache2/ports.conf || echo 'Listen 8080' >> /etc/apache2/ports.conf

# Usuarios de la intranet (pide la contraseña de forma interactiva)
[ -f /var/www/intranet/.htpasswd ] || htpasswd -c /var/www/intranet/.htpasswd mortadelo
htpasswd /var/www/intranet/.htpasswd filemon

a2enmod ssl rewrite
a2ensite website.conf intranet.conf

apachectl configtest
systemctl restart apache2
systemctl --no-pager status apache2
