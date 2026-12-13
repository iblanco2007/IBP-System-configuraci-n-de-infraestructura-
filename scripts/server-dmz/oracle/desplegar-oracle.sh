#!/bin/bash
# Despliega Oracle AI Database 26ai Free en Docker sobre server-dmz (ARM64).
# Oracle XE no tiene imagen para ARM64; se usa la edición Free (gvenzl/oracle-free).
# Requisito: la VM necesita unos 3 GB de RAM (ORA-01034 con menos, cap. 23).
# Uso: ./desplegar-oracle.sh   (ivanb debe estar en el grupo docker)
set -euo pipefail

CONTENEDOR=oracle-sgbd
VOLUMEN=oracle-data
IMAGEN=gvenzl/oracle-free:latest

if ! command -v docker >/dev/null; then
    sudo apt-get update
    sudo apt-get install -y docker.io
    sudo systemctl enable --now docker
    sudo usermod -aG docker "$USER"
    echo "Cierra sesión y vuelve a entrar para usar docker sin sudo." && exit 0
fi

read -r -s -p "Contraseña para SYS/SYSTEM: " ORACLE_PASSWORD; echo

docker volume create "$VOLUMEN" >/dev/null

docker run -d --name "$CONTENEDOR" \
    --restart unless-stopped \
    -p 1521:1521 \
    -e ORACLE_PASSWORD="$ORACLE_PASSWORD" \
    -v "$VOLUMEN":/opt/oracle/oradata \
    "$IMAGEN"

unset ORACLE_PASSWORD

echo "Esperando a que la base de datos esté lista..."
until docker logs "$CONTENEDOR" 2>&1 | grep -q "DATABASE IS READY TO USE"; do sleep 10; done

docker ps --filter name="$CONTENEDOR"
sudo ss -ltnp | grep 1521
echo "Conexión: sqlplus usuario@//10.0.116.1:1521/FREEPDB1"
echo "SYSDBA:   docker exec -it $CONTENEDOR sqlplus / as sysdba"
