-- =============================================================================
-- 99 · Recuperación de una fila con Flashback Query (incidencia del cap. 17.4)
-- Ejecutar como SYSDBA en FREEPDB1, lo antes posible tras el error (depende
-- de que los datos de deshacer -undo- sigan disponibles).
--   sqlplus / as sysdba
--   ALTER SESSION SET CONTAINER = FREEPDB1;
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK

ACCEPT id_emp   NUMBER PROMPT 'ID del empleado a recuperar: '
ACCEPT minutos  NUMBER PROMPT 'Minutos atrás (antes del cambio): '

-- 1. Ver la fila tal como estaba
SELECT id_empleado, nombre, apellidos, puesto, id_dpto
  FROM ibp_admin_ivanb.empleados
       AS OF TIMESTAMP (SYSTIMESTAMP - NUMTODSINTERVAL(&minutos, 'MINUTE'))
 WHERE id_empleado = &id_emp;

-- 2. Reinsertarla si fue borrada
INSERT INTO ibp_admin_ivanb.empleados
SELECT * FROM ibp_admin_ivanb.empleados
       AS OF TIMESTAMP (SYSTIMESTAMP - NUMTODSINTERVAL(&minutos, 'MINUTE'))
 WHERE id_empleado = &id_emp
   AND NOT EXISTS (SELECT 1 FROM ibp_admin_ivanb.empleados WHERE id_empleado = &id_emp);

COMMIT;

-- 3. Comprobación
SELECT id_empleado, nombre, apellidos, puesto, id_dpto
  FROM ibp_admin_ivanb.empleados WHERE id_empleado = &id_emp;
