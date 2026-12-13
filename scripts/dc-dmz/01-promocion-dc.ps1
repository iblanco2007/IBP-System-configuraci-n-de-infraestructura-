# =============================================================================
# 01 · Promoción de dc-dmz a controlador de dominio (tarea 6)
# Windows Server 2025 Standard ARM64 · IP 10.0.116.10 (reserva DHCP)
# Ejecutar en PowerShell como administrador. El equipo se reinicia al final.
# =============================================================================
$ErrorActionPreference = 'Stop'

Rename-Computer -NewName 'dc-dmz' -ErrorAction SilentlyContinue

# Roles AD DS y Servidor DNS con sus herramientas
Install-WindowsFeature -Name AD-Domain-Services, DNS -IncludeManagementTools

# Bosque nuevo: dominio raíz ad.ibp-system.com (NetBIOS AD), nivel 2025.
# El aviso de delegación DNS es esperado: la zona padre la sirve BIND9 (cap. 13.1).
$dsrm = Read-Host -AsSecureString 'Contraseña del modo de restauración (DSRM)'

Install-ADDSForest `
    -DomainName 'ad.ibp-system.com' `
    -DomainNetbiosName 'AD' `
    -ForestMode 'Win2025' `
    -DomainMode 'Win2025' `
    -InstallDns `
    -SafeModeAdministratorPassword $dsrm `
    -Force
