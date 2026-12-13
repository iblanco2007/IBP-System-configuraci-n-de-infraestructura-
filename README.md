# IBP System — Configuración de infraestructura (Sitio 116)

Scripts y ficheros de configuración del proyecto intermodular de **Iván Blanco Moreno** ([@iblanco2007](https://github.com/iblanco2007)): diseño, despliegue y validación de la infraestructura completa de una pyme sobre Microsoft Hyper-V (ARM64).

> IBP System S.L. (`ibp-system.com`) es una empresa ficticia. Personas, cuentas y datos son ficticios; dominios e IP son internos del laboratorio. **El repositorio no contiene contraseñas ni claves privadas**: todos los scripts las piden por teclado.

## Topología

| Zona | Red | Equipos |
|---|---|---|
| Exterior (red del aula) | 10.1.150.0/23 | eth0 de router116 (10.1.150.116) |
| DMZ | 10.0.116.0/24 | server-dmz (10.0.116.1), dc-dmz (10.0.116.10) |
| LAN | 10.116.0.0/16 | CLI-W11-IBM, CLI-UBU25-IBM (DHCP 10.116.100.0–10.116.200.255) |

```
 Anfitrión ──SSH 22022──► router116 ──SSH──► server-dmz / dc-dmz
 (aula)                  NAT · iptables DROP · DHCP · bastión
                            │                     │
                           LAN ◄──── DROP ──── DMZ
```

| Equipo | Sistema | Funciones |
|---|---|---|
| router116 | Ubuntu Server 24.04 LTS | Router, NAT, cortafuegos iptables, DHCP, bastión SSH |
| server-dmz | Ubuntu Server 24.04 LTS | BIND9, Apache + PHP, ProFTPD, MariaDB, Oracle Free (Docker), Nagios Core |
| dc-dmz | Windows Server 2025 | Active Directory `ad.ibp-system.com`, DNS de AD, GPO |
| CLI-W11-IBM | Windows 11 Pro | Puesto de empleado unido al dominio |
| CLI-UBU25-IBM | Ubuntu 25 Desktop | Puesto Linux unido al dominio (SSSD) |

## Estructura del repositorio

```
scripts/
  router116/
    netplan/01-network.yaml           IP estáticas, una sola ruta por defecto y rutas a otros sitios
    firewall/firewall.rules           Script iptables (DROP, NAT, DNAT, AD)
    firewall/firewall.service         Servicio systemd que carga las reglas al arrancar
    firewall/instalar-firewall.sh
    ssh/00-bastionado.conf            Puerto 22022, solo clave, sin root, AllowUsers
    ssh/banner_corporativo
    ssh/bastionar-ssh.sh
    ssh/config                        Alias del segundo salto (server-dmz, server-adds)
    ssh/tunel-mariadb.sh              Túnel cifrado a MariaDB (127.0.0.1:3306)
    dhcp/dhcpd.conf                   Ámbitos DMZ y LAN con reservas por MAC
    dhcp/isc-dhcp-server              Escucha solo en eth1 y eth2
  anfitrion/ssh-config                Primer salto hacia el bastión
  server-dmz/
    bind/                             named.conf.options/local, 4 zonas primarias, secundarias y reenvío a AD
    apache/                           website.conf (80→443), intranet.conf (8080), .htaccess, instalador
    proftpd/                          VirtualHost 2121 y usuarios virtuales con ftpasswd
    oracle/desplegar-oracle.sh        Oracle AI Database 26ai Free en Docker (gvenzl/oracle-free)
    oracle/sql/                       Esquema, roles, perfiles y automatización PL/SQL (ver 00_ejecutar_todo.sql)
    nagios/                           Instalación de Nagios Core 4.5.2, chequeos y acceso restringido
  dc-dmz/                             PowerShell: promoción del DC, DNS, OU/grupos/usuarios, GPO, OpenSSH
  clientes/                           Unión al dominio de Windows 11 y Ubuntu (realmd + SSSD)
  pruebas/                            Auditoría SSH, verificación de requisitos y batería FTP
```

## Orden de despliegue

Todas las rutas cuelgan de `scripts/`.


1. **router116**: netplan → `instalar-firewall.sh` → DHCP → `bastionar-ssh.sh`
2. **server-dmz**: `instalar-bind.sh` → `instalar-web.sh` → `crear-usuarios-ftp.sh` → `desplegar-oracle.sh` + `oracle/sql/` → `instalar-nagios.sh`
3. **dc-dmz**: scripts `01` a `05` en orden
4. **clientes**: unión al dominio
5. **pruebas**: `verificar-requisitos.sh`, `auditoria-ssh.sh`, `pruebas-ftp.sh`

Cada cambio sigue el procedimiento de la memoria: punto de control en Hyper-V, aplicar, validar sintaxis (`named-checkconf`, `dhcpd -t`, `apachectl configtest`, `proftpd -t`, `sshd -t`) y probar el caso permitido **y el denegado**.

## Automatización de Oracle

| Script | Objeto | Función |
|---|---|---|
| P01 | `ibp_log_acciones`, `ibp_log_errores`, `ibp_registrar_error` | Registro con transacción autónoma |
| P02 | `ibp_buscar_equipo` | Control de `NO_DATA_FOUND` y `OTHERS` |
| P03 | `ibp_revisar_incidencias` + `JOB_IBP_INCIDENCIAS_IVANB` | Revisión programada con DBMS_SCHEDULER |
| P04 | `trg_ibp_ddl_ivanb` | Auditoría de DDL del esquema |
| P05 | `trg_ibp_validar_incidencias` | Reglas de negocio (-20201 a -20203) |
| P06 | `trg_ibp_audit_empleados`, `trg_ibp_audit_equipos` | Auditoría de altas, cambios y bajas |
| P07 | `v_ibp_incidencias_abiertas` + INSTEAD OF | Alta por hostname y correo del técnico |
| P08 | `trg_ibp_baja_equipo` | Baja controlada de equipos (-20401) |
| P09 | Pruebas | IDs reservados y parada ante el primer error inesperado |

## Estado y hoja de ruta

Pendientes señalados con `PENDIENTE (cap. 24)` en los propios ficheros: limitar el 1521 por origen, reducir el rango pasivo de FTP (solapa con el RPC de AD), FTPS, certificado de CA, dominio de búsqueda `intranet.local`, no entregar DNS públicos a equipos del dominio, GPO de bloqueo USB, servidor de ficheros y copias de seguridad.

La redirección del 22022 de eth0 hacia server-dmz detectada en la auditoría **no se incluye** en `firewall.rules`, para respetar el acceso en dos saltos del bastión.

## Nota sobre el origen de los ficheros

Los ficheros se han reconstruido a partir de la memoria técnica (capturas y Anexo A). Los que en la memoria solo aparecen en parte (zona inversa de la LAN, cuerpo completo de algunos procedimientos PL/SQL, scripts de PowerShell e instaladores) siguen lo descrito en el documento y conviene revisarlos contra el laboratorio antes de ejecutarlos.

## Normas de referencia

ISO/IEC 27001:2022 · ENS (RD 311/2022, categoría MEDIA) · MAGERIT v3 · CIS Controls v8.1 · NIST CSF 2.0 · ITIL 4

## Autor

**Iván Blanco Moreno**

- GitHub: [github.com/iblanco2007](https://github.com/iblanco2007)
- Proyecto: [IBP-System-configuraci-n-de-infraestructura-](https://github.com/iblanco2007/IBP-System-configuraci-n-de-infraestructura-)
