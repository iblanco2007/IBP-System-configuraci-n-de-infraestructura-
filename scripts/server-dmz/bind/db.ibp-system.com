; /etc/bind/db.ibp-system.com
; Zona maestra BIND9, administrador: Iván Blanco
$ORIGIN ibp-system.com.
$TTL 604800   ; 7D
@   IN  SOA   ns1.ibp-system.com. admin.ibp-system.com. (
              2026111701  ; Serial
              604800      ; Refresh (7D)
              86400       ; Retry (1D)
              2419200     ; Expire (4W)
              604800 )    ; Negative Cache TTL (7D)
;
;Servidor de nombres:
@           IN      NS      ns1.ibp-system.com.     ;master
ns1         IN      A       10.0.116.1
ns1         IN      AAAA    2001:db8::10:0:116:1
@           IN      A       10.0.116.1
;
;Ejemplos de hosts del dominio:
server116   IN      A       10.0.116.1
bastion116  IN      A       10.0.116.253
printer     IN      A       10.0.116.33
printer     IN      AAAA    2001:db8::10.0.116.33
accounting  IN      A       10.116.133.27
autodesk    IN      A       10.116.110.132
;
;Ejemplos de alias:
ftp         IN      CNAME   server116
www         IN      CNAME   server116
web         IN      CNAME   server116
