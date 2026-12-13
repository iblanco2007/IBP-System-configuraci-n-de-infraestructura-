-- =============================================================================
-- 05 · Pruebas de acceso por rol desde otra máquina (apartado 17.3)
-- Desde router116:
--   sqlplus ibp_rrhh_ivanb@//10.0.116.1:1521/FREEPDB1 @05_pruebas_privilegios.sql
-- Cada usuario prueba una operación permitida y otras que deben fallar.
-- Aquí NO se usa WHENEVER SQLERROR EXIT: los errores son el resultado esperado.
-- Se usan identificadores reservados (9xxx) para no tocar datos reales.
-- =============================================================================
SET SERVEROUTPUT ON
SELECT USER AS usuario,
       SYS_CONTEXT('USERENV','IP_ADDRESS') AS ip_origen,
       SYS_CONTEXT('USERENV','CON_NAME')   AS pdb
  FROM dual;

PROMPT == Lectura (todos los roles pueden leer alguna tabla) ==
SELECT COUNT(*) AS empleados FROM ibp_empleados_ivanb;

PROMPT == RRHH: alta de empleado (permitido solo a IBP_RRHH_IVANB) ==
INSERT INTO ibp_empleados_ivanb (id_empleado, nombre, apellidos, email, puesto, id_dpto)
VALUES (9001, 'Prueba', 'Rol RRHH', 'prueba9001@site116.local', 'Becario', 20);
ROLLBACK;

PROMPT == Soporte: alta de incidencia (permitido solo a IBP_TECNICO_IVANB) ==
INSERT INTO ibp_incidencias_ivanb (id_equipo, id_tecnico, descripcion)
VALUES (4, 1002, 'Prueba de privilegios');
ROLLBACK;

PROMPT == Borrado (debe fallar para todos: ORA-41900 / ORA-01031) ==
DELETE FROM ibp_equipos_ivanb WHERE id_equipo = 9999;

PROMPT == Crear tablas (debe fallar: ORA-01031) ==
CREATE TABLE prueba_sin_privilegios (id NUMBER);
