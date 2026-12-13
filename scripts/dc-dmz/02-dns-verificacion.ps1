# =============================================================================
# 02 · DNS integrado: reenviador hacia BIND9 y verificación del controlador
# Ejecutar en dc-dmz tras la promoción.
# =============================================================================
$ErrorActionPreference = 'Stop'

# De AD hacia BIND9: ibp-system.com e Internet se resuelven por server-dmz
Add-DnsServerForwarder -IPAddress 10.0.116.1 -PassThru

# Nivel funcional del bosque y del dominio
Get-ADForest | Select-Object Name, ForestMode, SchemaMaster, DomainNamingMaster
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, PDCEmulator

# Pruebas de DNS del controlador
dcdiag /test:dns

# Registros SRV que necesitan los clientes
Resolve-DnsName _ldap._tcp.dc._msdcs.ad.ibp-system.com -Type SRV
Resolve-DnsName _kerberos._tcp.dc._msdcs.ad.ibp-system.com -Type SRV
nslookup dc-dmz.ad.ibp-system.com 10.0.116.10
