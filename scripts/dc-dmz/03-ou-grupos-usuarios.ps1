# =============================================================================
# 03 · Estructura del directorio, grupos y cuentas (tarea 8)
# OU Madrid con Usuarios, Grupos y Equipos. Permisos siempre a grupos.
# Las contraseñas se piden con Read-Host -AsSecureString (no se guardan).
# =============================================================================
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$dominio  = 'DC=ad,DC=ibp-system,DC=com'
$ouMadrid = "OU=Madrid,$dominio"
$ouUsuarios = "OU=Usuarios,$ouMadrid"
$ouGrupos   = "OU=Grupos,$ouMadrid"
$ouEquipos  = "OU=Equipos,$ouMadrid"

# --- Unidades organizativas ---
New-ADOrganizationalUnit -Name 'Madrid'   -Path $dominio
New-ADOrganizationalUnit -Name 'Usuarios' -Path $ouMadrid
New-ADOrganizationalUnit -Name 'Grupos'   -Path $ouMadrid
New-ADOrganizationalUnit -Name 'Equipos'  -Path $ouMadrid

# Los equipos nuevos que se unan al dominio caen en OU=Equipos
redircmp $ouEquipos

# --- Grupos de seguridad (ámbito global) ---
$grupos = @(
    @{ Nombre = 'GG_Madrid';         Desc = 'Todos los empleados de la sede' },
    @{ Nombre = 'GG_Administracion'; Desc = 'Administracion y finanzas' },
    @{ Nombre = 'GG_Ventas';         Desc = 'Comercial y atencion al cliente' },
    @{ Nombre = 'GG_Sistemas_TI';    Desc = 'Administracion de sistemas' }
)
foreach ($g in $grupos) {
    New-ADGroup -Name $g.Nombre -GroupScope Global -GroupCategory Security `
                -Path $ouGrupos -Description $g.Desc
}
Add-ADGroupMember -Identity 'Domain Admins' -Members 'GG_Sistemas_TI'

# --- Cuentas (empleados ficticios) ---
$cuentas = @(
    @{ Sam = 'admin.ti';    Nombre = 'Admin';  Apellido = 'Sistemas TI'; Grupos = @('GG_Sistemas_TI') },
    @{ Sam = 'iblanco';     Nombre = 'Ivan';   Apellido = 'Blanco';      Grupos = @('GG_Madrid') },
    @{ Sam = 'ana.garcia';  Nombre = 'Ana';    Apellido = 'Garcia Lopez'; Grupos = @('GG_Madrid','GG_Administracion') },
    @{ Sam = 'carlos.ruiz'; Nombre = 'Carlos'; Apellido = 'Ruiz Perez';  Grupos = @('GG_Madrid','GG_Ventas') }
)

foreach ($c in $cuentas) {
    $pwd = Read-Host -AsSecureString "Contraseña para $($c.Sam)"
    New-ADUser -Name "$($c.Nombre) $($c.Apellido)" `
               -GivenName $c.Nombre -Surname $c.Apellido `
               -SamAccountName $c.Sam `
               -UserPrincipalName "$($c.Sam)@ad.ibp-system.com" `
               -Path $ouUsuarios `
               -AccountPassword $pwd -Enabled $true
    foreach ($grupo in $c.Grupos) {
        Add-ADGroupMember -Identity $grupo -Members $c.Sam
    }
}

Get-ADUser -SearchBase $ouUsuarios -Filter * | Select-Object SamAccountName, DistinguishedName
Get-ADGroup -SearchBase $ouGrupos -Filter * | ForEach-Object {
    "{0}: {1}" -f $_.Name, ((Get-ADGroupMember $_ | Select-Object -ExpandProperty SamAccountName) -join ', ')
}
