# =============================================================================
# 05 · OpenSSH en dc-dmz para el segundo salto del bastión (alias server-adds)
# La clave pública del bastión (id_ed25519_interno.pub) se copia en
# administrators_authorized_keys, que exige permisos restringidos.
# =============================================================================
$ErrorActionPreference = 'Stop'

Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Set-Service -Name sshd -StartupType Automatic
Start-Service sshd

# Solo desde el bastión (router116 en la DMZ)
New-NetFirewallRule -Name 'SSH-desde-bastion' -DisplayName 'OpenSSH desde router116' `
    -Direction Inbound -Protocol TCP -LocalPort 22 -RemoteAddress 10.0.116.253 -Action Allow

$clave = Read-Host 'Pega la clave pública de router116 (ssh-ed25519 ...)'
$fichero = "$env:ProgramData\ssh\administrators_authorized_keys"
Add-Content -Path $fichero -Value $clave
icacls.exe $fichero /inheritance:r /grant 'Administrators:F' /grant 'SYSTEM:F'

Restart-Service sshd
