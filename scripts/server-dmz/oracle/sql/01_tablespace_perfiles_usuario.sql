-- =============================================================================
-- 01 · Tablespace, perfiles y usuario propietario (tarea 12)
-- Ejecutar como SYSDBA en FREEPDB1:
--   docker exec -it oracle-sgbd sqlplus / as sysdba
--   ALTER SESSION SET CONTAINER = FREEPDB1;
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SHOW CON_NAME

CREATE TABLESPACE ts_ibp_ivanb
  DATAFILE '/opt/oracle/oradata/FREE/FREEPDB1/ts_ibp_ivanb01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Perfil de administración: 3 sesiones, bloqueo tras 5 intentos,
-- caducidad 180 días, inactividad 60 min
CREATE PROFILE ibp_perfil_admin_ivanb LIMIT
  SESSIONS_PER_USER     3
  FAILED_LOGIN_ATTEMPTS 5
  PASSWORD_LOCK_TIME    1
  PASSWORD_LIFE_TIME    180
  IDLE_TIME             60;

-- Perfil de usuario: 2 sesiones, bloqueo tras 3 intentos,
-- caducidad 90 días, inactividad 15 min, conexión máxima 4 h
CREATE PROFILE ibp_perfil_usuario_ivanb LIMIT
  SESSIONS_PER_USER     2
  FAILED_LOGIN_ATTEMPTS 3
  PASSWORD_LOCK_TIME    1
  PASSWORD_LIFE_TIME    90
  IDLE_TIME             15
  CONNECT_TIME          240;

-- Usuario propietario del esquema (la contraseña no se guarda en el repo)
ACCEPT pwd_admin CHAR PROMPT 'Contraseña de IBP_ADMIN_IVANB: ' HIDE
CREATE USER ibp_admin_ivanb IDENTIFIED BY "&pwd_admin"
  DEFAULT TABLESPACE ts_ibp_ivanb
  QUOTA UNLIMITED ON ts_ibp_ivanb
  PROFILE ibp_perfil_admin_ivanb;
UNDEFINE pwd_admin

GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE TO ibp_admin_ivanb;

-- Privilegios mínimos para la automatización (apartado 17.4)
GRANT CREATE PROCEDURE, CREATE TRIGGER, CREATE JOB TO ibp_admin_ivanb;
