#!/bin/bash
# Batería de pruebas de ProFTPD (tabla 36). Requiere lftp.
# Uso: ./pruebas-ftp.sh [servidor] [puerto]
SERVIDOR="${1:-10.1.150.116}"
PUERTO="${2:-2121}"

echo "== Cuenta bloqueada: filemon116 (esperado 530 Login incorrect)"
read -r -s -p "Contraseña de filemon116: " P1; echo
lftp -p "$PUERTO" -u "filemon116,$P1" -e "ls; bye" "$SERVIDOR" 2>&1 | tail -n 2

echo "== Carpeta de solo lectura: bacterio116 sube a ~/html (esperado 550)"
read -r -s -p "Contraseña de bacterio116: " P2; echo
echo prueba > /tmp/prueba-ftp.txt
lftp -p "$PUERTO" -u "bacterio116,$P2" -e "cd html; put /tmp/prueba-ftp.txt; bye" "$SERVIDOR" 2>&1 | tail -n 2

echo "== Acceso permitido: webmaster116 lista en modo pasivo (esperado OK)"
read -r -s -p "Contraseña de webmaster116: " P3; echo
lftp -p "$PUERTO" -u "webmaster116,$P3" -e "set ftp:passive-mode on; ls; bye" "$SERVIDOR" 2>&1 | tail -n 5

echo
echo "Bloqueo por IP: lanzar desde CLI-UBU25-IBM (10.116.109.51) -> esperado 421"
echo "Registros en server-dmz: sudo tail -n 20 /var/log/proftpd/proftpd.log"
rm -f /tmp/prueba-ftp.txt
