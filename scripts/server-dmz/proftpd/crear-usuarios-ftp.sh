#!/bin/bash
# Crea los directorios, grupos y usuarios virtuales de ProFTPD (capítulo 16.2).
# Las contraseñas se piden de forma interactiva con ftpasswd.
# Uso: sudo ./crear-usuarios-ftp.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PASSWD=/etc/proftpd/ftpd116.passwd
GROUP=/etc/proftpd/ftpd116.group

apt-get update
apt-get install -y proftpd-basic
cp -n /etc/proftpd/proftpd.conf /etc/proftpd/proftpd.conf.orig

# Directorios de los usuarios virtuales
mkdir -p /srv/ftpdir/mortadelo116/html /srv/ftpdir/filemon116 \
         /srv/ftpdir/bacterio116/html /var/www/website/html
chown -R 2000:3000 /srv/ftpdir/mortadelo116 /srv/ftpdir/filemon116
chown -R 2099:3099 /srv/ftpdir/bacterio116 /var/www/website
chmod -R 750 /srv/ftpdir /var/www/website

# Grupos virtuales
ftpasswd --group --name=dpto-sistemas --gid=3000 --member=mortadelo116 --member=filemon116 --file=$GROUP
ftpasswd --group --name=staff         --gid=3099 --member=webmaster116 --member=bacterio116 --file=$GROUP

# Usuarios virtuales (sin shell)
ftpasswd --passwd --name=mortadelo116 --home=/srv/ftpdir/mortadelo116 --shell=/bin/false --uid=2000 --gid=3000 --file=$PASSWD
ftpasswd --passwd --name=filemon116   --home=/srv/ftpdir/filemon116   --shell=/bin/false --uid=2000 --gid=3000 --file=$PASSWD
ftpasswd --passwd --name=bacterio116  --home=/srv/ftpdir/bacterio116  --shell=/bin/false --uid=2099 --gid=3099 --file=$PASSWD
ftpasswd --passwd --name=webmaster116 --home=/var/www/website         --shell=/bin/false --uid=2099 --gid=3099 --file=$PASSWD

chmod 440 $PASSWD $GROUP
chown proftpd:root $PASSWD $GROUP 2>/dev/null || true

# VirtualHost del puerto 2121
install -m 644 "$DIR/ibp-system.conf" /etc/proftpd/conf.d/ibp-system.conf

proftpd -t
systemctl restart proftpd
ss -ltnp | grep 2121
