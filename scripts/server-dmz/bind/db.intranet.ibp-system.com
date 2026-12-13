; /etc/bind/db.intranet.ibp-system.com
$ORIGIN intranet.ibp-system.com.
$TTL 604800
@   IN  SOA   ns1.intranet.ibp-system.com. admin.intranet.ibp-system.com. (
              2026111702  ; Serial
              604800      ; Refresh
              86400       ; Retry
              2419200     ; Expire
              604800 )    ; Negative Cache TTL
;
@           IN  NS  ns1.intranet.ibp-system.com.

ns1         IN  A   10.0.116.1
server116   IN  A   10.0.116.1
mail        IN  A   10.0.116.13
imap        IN  A   10.0.116.11
smtp        IN  A   10.0.116.12
; Registros obligatorios
@           IN  MX  10  smtp.intranet.ibp-system.com.
@           IN  MX  20  imap.intranet.ibp-system.com.
_sip._udp   IN  SRV 10 0 5060 mail.intranet.ibp-system.com.
; Ejemplo de cliente LAN (también en la zona inversa)
cliente1    IN  A   10.116.100.15
