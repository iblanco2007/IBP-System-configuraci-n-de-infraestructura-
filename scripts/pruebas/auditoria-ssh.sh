#!/bin/bash
# Pruebas de auditoría del bastionado SSH (tabla 24). Ejecutar en router116.
# Cada prueba muestra el caso permitido y el denegado.
BASTION=10.1.150.116
DMZ=10.0.116.1

prueba() { echo; echo "== $1"; echo "\$ $2"; eval "$2" 2>&1 | grep -v '^\*' | tail -n 3; }

prueba "Puerto estándar cerrado (esperado: Connection refused)" \
       "ssh -o ConnectTimeout=5 -p 22 ivanb@$BASTION exit"
prueba "root no puede entrar (esperado: Permission denied)" \
       "ssh -o BatchMode=yes -o PubkeyAuthentication=no -p 22022 root@$DMZ exit"
prueba "Usuario fuera de AllowUsers (esperado: Permission denied)" \
       "ssh -o BatchMode=yes -p 22022 auditor@$DMZ exit"
prueba "Acceso legítimo al segundo salto (esperado: OK)" \
       "ssh -o BatchMode=yes server-dmz 'hostname && echo OK'"

echo; echo "== Intentos bloqueados registrados por sshd"
sudo journalctl -u ssh -n 30 --no-pager | grep -Ei 'not allowed|maximum authentication|invalid user' || true
