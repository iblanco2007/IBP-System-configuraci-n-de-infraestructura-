# =============================================================================
# CLI-W11-IBM · Unión al dominio ad.ibp-system.com y comprobaciones
# Ejecutar en PowerShell como administrador local. Reinicia al terminar.
# =============================================================================
$ErrorActionPreference = 'Stop'

# El DNS lo entrega el DHCP (10.0.116.1); BIND9 reenvía ad.ibp-system.com a dc-dmz
Resolve-DnsName _ldap._tcp.dc._msdcs.ad.ibp-system.com -Type SRV
nltest /dsgetdc:ad.ibp-system.com

$cred = Get-Credential -Message 'Cuenta con permiso para unir equipos (AD\admin.ti)'
Add-Computer -DomainName 'ad.ibp-system.com' -NewName 'CLI-W11-IBM' `
             -OUPath 'OU=Equipos,OU=Madrid,DC=ad,DC=ibp-system,DC=com' `
             -Credential $cred -Restart

# Tras reiniciar, con sesión de un empleado (p. ej. AD\ana.garcia):
#   whoami /groups               -> AD\GG_Madrid, AD\GG_Administracion
#   klist                        -> TGT emitido por dc-dmz
#   gpupdate /force
#   gpresult /r /scope user      -> GPO_Madrid_Usuarios aplicada
#   control                      -> bloqueado por la directiva
