#!/bin/bash
# Compila e instala Nagios Core 4.5.2 y los plugins 2.4.6 en server-dmz.
# La consola /nagios exige usuario nagiosadmin y solo admite el anfitrión
# de administración (los clientes de la LAN no pueden abrirla).
# Uso: sudo ./instalar-nagios.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
NAGIOS_VER=4.5.2
PLUGINS_VER=2.4.6
SRC=/usr/local/src

apt-get update
apt-get install -y build-essential autoconf gcc libc6 make wget unzip openssl libssl-dev \
                   apache2 php libapache2-mod-php libgd-dev \
                   libmcrypt-dev bc gawk dc snmp libnet-snmp-perl gettext

# Usuario de servicio sin privilegios y grupo de comandos externos
id nagios >/dev/null 2>&1 || useradd -m -s /usr/sbin/nologin nagios
getent group nagcmd >/dev/null || groupadd nagcmd
usermod -aG nagcmd nagios
usermod -aG nagcmd www-data

# --- Nagios Core ---
cd "$SRC"
wget -q -O nagios-$NAGIOS_VER.tar.gz \
  "https://github.com/NagiosEnterprises/nagioscore/releases/download/nagios-$NAGIOS_VER/nagios-$NAGIOS_VER.tar.gz"
tar xzf nagios-$NAGIOS_VER.tar.gz
cd nagios-$NAGIOS_VER
./configure --with-command-group=nagcmd --with-httpd-conf=/etc/apache2/sites-available
make all
make install
make install-init
make install-commandmode
make install-config
make install-webconf

# --- Plugins ---
cd "$SRC"
wget -q -O nagios-plugins-$PLUGINS_VER.tar.gz \
  "https://github.com/nagios-plugins/nagios-plugins/releases/download/release-$PLUGINS_VER/nagios-plugins-$PLUGINS_VER.tar.gz"
tar xzf nagios-plugins-$PLUGINS_VER.tar.gz
cd nagios-plugins-$PLUGINS_VER
./configure --with-nagios-user=nagios --with-nagios-group=nagios
make
make install

# --- Configuración propia ---
install -m 644 -o nagios -g nagios "$DIR/cliente_web.cfg" /usr/local/nagios/etc/objects/cliente_web.cfg
grep -q 'cliente_web.cfg' /usr/local/nagios/etc/nagios.cfg || \
  echo 'cfg_file=/usr/local/nagios/etc/objects/cliente_web.cfg' >> /usr/local/nagios/etc/nagios.cfg

# Umbrales de disco: WARNING < 20 % libre, CRITICAL < 10 % (valores de
# localhost.cfg: check_local_disk!20%!10%!/)
# Chequeo SSH en el puerto bastionado (evita el falso CRITICAL, cap. 18.4)
sed -i 's|check_command\s*check_ssh$|check_command           check_ssh!-p 22022|' /usr/local/nagios/etc/objects/localhost.cfg

# Restricción de acceso a la consola
install -m 644 "$DIR/nagios-apache.conf" /etc/apache2/sites-available/nagios.conf

# Usuario de la consola (contraseña interactiva)
htpasswd -c /usr/local/nagios/etc/htpasswd.users nagiosadmin

a2enmod cgi rewrite
a2ensite nagios.conf

/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl enable --now nagios
systemctl restart apache2
systemctl --no-pager status nagios
