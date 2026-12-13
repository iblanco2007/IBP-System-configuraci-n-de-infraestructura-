# =============================================================================
# 04 · GPO_Madrid_Usuarios: prohíbe el acceso a Configuración y Panel de control
# Directiva de usuario vinculada a OU=Usuarios,OU=Madrid. Las cuentas de
# administración (CN=Users) quedan fuera de su alcance a propósito.
# Contribuye a op.exp.2 del ENS (configuración de seguridad).
# =============================================================================
$ErrorActionPreference = 'Stop'
Import-Module GroupPolicy

$gpo    = 'GPO_Madrid_Usuarios'
$vinculo = 'OU=Usuarios,OU=Madrid,DC=ad,DC=ibp-system,DC=com'

New-GPO -Name $gpo -Comment 'Restricciones para empleados de la sede de Madrid (GG_Madrid)'

# Plantillas administrativas > Panel de control >
# "Prohibir el acceso a Configuración del PC y a Panel de control" = Habilitada
Set-GPRegistryValue -Name $gpo `
    -Key 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' `
    -ValueName 'NoControlPanel' -Type DWord -Value 1

New-GPLink -Name $gpo -Target $vinculo -LinkEnabled Yes

# Aplicación solo al grupo GG_Madrid (además de estar en la OU)
Set-GPPermission -Name $gpo -TargetName 'GG_Madrid' -TargetType Group -PermissionLevel GpoApply
Set-GPPermission -Name $gpo -TargetName 'Authenticated Users' -TargetType Group -PermissionLevel GpoRead -Replace

Get-GPInheritance -Target $vinculo

# PENDIENTE (cap. 24, requisito V04): GPO de bloqueo de almacenamiento USB.
