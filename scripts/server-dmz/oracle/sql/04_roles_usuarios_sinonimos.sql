-- =============================================================================
-- 04 · Roles por función, usuarios con mínimos privilegios y sinónimos
-- Ejecutar como SYSDBA en FREEPDB1
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SHOW CON_NAME

CREATE ROLE ibp_rol_rrhh_ivanb;
CREATE ROLE ibp_rol_soporte_ivanb;
CREATE ROLE ibp_rol_consulta_ivanb;

GRANT CREATE SESSION TO ibp_rol_rrhh_ivanb, ibp_rol_soporte_ivanb, ibp_rol_consulta_ivanb;

-- RRHH: lee departamentos; lee, inserta y modifica empleados
GRANT SELECT                 ON ibp_admin_ivanb.departamentos TO ibp_rol_rrhh_ivanb;
GRANT SELECT, INSERT, UPDATE ON ibp_admin_ivanb.empleados     TO ibp_rol_rrhh_ivanb;

-- Soporte: lee empleados; lee y modifica equipos; lee, inserta y modifica incidencias
GRANT SELECT                 ON ibp_admin_ivanb.empleados     TO ibp_rol_soporte_ivanb;
GRANT SELECT, UPDATE         ON ibp_admin_ivanb.equipos       TO ibp_rol_soporte_ivanb;
GRANT SELECT, INSERT, UPDATE ON ibp_admin_ivanb.incidencias   TO ibp_rol_soporte_ivanb;

-- Consulta: solo lectura de las cuatro tablas
GRANT SELECT ON ibp_admin_ivanb.departamentos TO ibp_rol_consulta_ivanb;
GRANT SELECT ON ibp_admin_ivanb.empleados     TO ibp_rol_consulta_ivanb;
GRANT SELECT ON ibp_admin_ivanb.equipos       TO ibp_rol_consulta_ivanb;
GRANT SELECT ON ibp_admin_ivanb.incidencias   TO ibp_rol_consulta_ivanb;

-- Usuarios (contraseñas pedidas por teclado, nunca en el repositorio)
ACCEPT pwd_rrhh     CHAR PROMPT 'Contraseña de IBP_RRHH_IVANB: '     HIDE
ACCEPT pwd_tecnico  CHAR PROMPT 'Contraseña de IBP_TECNICO_IVANB: '  HIDE
ACCEPT pwd_consulta CHAR PROMPT 'Contraseña de IBP_CONSULTA_IVANB: ' HIDE

CREATE USER ibp_rrhh_ivanb     IDENTIFIED BY "&pwd_rrhh"     DEFAULT TABLESPACE ts_ibp_ivanb PROFILE ibp_perfil_usuario_ivanb;
CREATE USER ibp_tecnico_ivanb  IDENTIFIED BY "&pwd_tecnico"  DEFAULT TABLESPACE ts_ibp_ivanb PROFILE ibp_perfil_usuario_ivanb;
CREATE USER ibp_consulta_ivanb IDENTIFIED BY "&pwd_consulta" DEFAULT TABLESPACE ts_ibp_ivanb PROFILE ibp_perfil_usuario_ivanb;

UNDEFINE pwd_rrhh
UNDEFINE pwd_tecnico
UNDEFINE pwd_consulta

GRANT ibp_rol_rrhh_ivanb     TO ibp_rrhh_ivanb;
GRANT ibp_rol_soporte_ivanb  TO ibp_tecnico_ivanb;
GRANT ibp_rol_consulta_ivanb TO ibp_consulta_ivanb;

-- Sinónimos públicos para consultar sin anteponer el esquema
CREATE PUBLIC SYNONYM ibp_departamentos_ivanb FOR ibp_admin_ivanb.departamentos;
CREATE PUBLIC SYNONYM ibp_empleados_ivanb     FOR ibp_admin_ivanb.empleados;
CREATE PUBLIC SYNONYM ibp_equipos_ivanb       FOR ibp_admin_ivanb.equipos;
CREATE PUBLIC SYNONYM ibp_incidencias_ivanb   FOR ibp_admin_ivanb.incidencias;

-- Comprobación en el diccionario de datos
SELECT profile, resource_name, limit FROM dba_profiles
 WHERE profile LIKE 'IBP%' AND limit NOT IN ('DEFAULT','UNLIMITED') ORDER BY 1,2;
SELECT username, profile, default_tablespace, account_status FROM dba_users WHERE username LIKE 'IBP%' ORDER BY 1;
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee LIKE 'IBP%' ORDER BY 1;
SELECT grantee, table_name, privilege FROM dba_tab_privs WHERE grantee LIKE 'IBP%' ORDER BY 1,2,3;
SELECT synonym_name, table_owner, table_name FROM dba_synonyms WHERE synonym_name LIKE 'IBP%' ORDER BY 1;
