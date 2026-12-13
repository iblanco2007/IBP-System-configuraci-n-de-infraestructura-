-- =============================================================================
-- P09 · Pruebas de la automatización (P04-P08)
-- Lección de la incidencia del empleado 1006 (cap. 17.4 y 23):
--   - se usan SOLO identificadores reservados (99xx) y se comprueba antes que
--     no existen;
--   - los bloques que deben fallar se capturan uno a uno; cualquier otro error
--     detiene el script y deshace los cambios.
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON

-- 0. Comprobar que los identificadores de prueba están libres
DECLARE
  v_n PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_n FROM empleados WHERE id_empleado BETWEEN 9900 AND 9999;
  IF v_n > 0 THEN RAISE_APPLICATION_ERROR(-20999, 'Hay empleados en el rango reservado 9900-9999'); END IF;
  SELECT COUNT(*) INTO v_n FROM equipos WHERE id_equipo BETWEEN 9900 AND 9999;
  IF v_n > 0 THEN RAISE_APPLICATION_ERROR(-20999, 'Hay equipos en el rango reservado 9900-9999'); END IF;
END;
/

-- Procedimiento auxiliar: ejecuta una sentencia que DEBE fallar con un código
CREATE OR REPLACE PROCEDURE ibp_esperar_error (p_sql VARCHAR2, p_codigo NUMBER) AS
BEGIN
  EXECUTE IMMEDIATE p_sql;
  RAISE_APPLICATION_ERROR(-20998, 'Se esperaba el error ' || p_codigo || ' y no se produjo');
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = p_codigo THEN
      DBMS_OUTPUT.PUT_LINE('OK  (' || p_codigo || ') ' || SUBSTR(SQLERRM, 1, 80));
    ELSE
      RAISE;
    END IF;
END;
/

-- P05 · Regla 1: incidencia de un equipo de RED sin prioridad -> ALTA
INSERT INTO incidencias (id_equipo, id_tecnico, descripcion, prioridad)
VALUES (2, 1001, 'Revisar reglas DNAT del puerto 1521', NULL);

-- P05 · Reglas 2, 3 y 4
EXEC ibp_esperar_error(q'[INSERT INTO incidencias (id_equipo, descripcion, fecha) VALUES (4, 'Prueba con fecha futura', SYSDATE + 7)]', -20201);
EXEC ibp_esperar_error(q'[UPDATE incidencias SET estado = 'CERRADA' WHERE id_incidencia = 4]', -20202);
EXEC ibp_esperar_error(q'[UPDATE incidencias SET estado = 'ABIERTA' WHERE id_incidencia = 1]', -20203);

-- P06 · Auditoría con un empleado y un equipo de prueba (IDs reservados)
INSERT INTO empleados (id_empleado, nombre, apellidos, email, puesto, id_dpto)
VALUES (9901, 'Prueba', 'Auditoria', 'prueba9901@site116.local', 'Becaria de sistemas', 10);
UPDATE empleados SET puesto = 'Tecnica junior' WHERE id_empleado = 9901;
DELETE FROM empleados WHERE id_empleado = 9901;

-- P07 · Alta a través de la vista y equipo inexistente
INSERT INTO v_ibp_incidencias_abiertas (hostname, descripcion, prioridad, email_tecnico)
VALUES ('CLI-W11-IBM', 'Instalar extension SQL Developer', 'BAJA', 'lgarcia@site116.local');
EXEC ibp_esperar_error(q'[INSERT INTO v_ibp_incidencias_abiertas (hostname, descripcion) VALUES ('PC-FANTASMA', 'Prueba')]', -20301);

-- P08 · Baja controlada
INSERT INTO equipos VALUES (9999, 'PC-BAJA-PRUEBA', 'SOBREMESA', NULL, 1004);
INSERT INTO incidencias (id_equipo, id_tecnico, descripcion, prioridad, estado)
VALUES (9999, 1002, 'Equipo obsoleto: retirar', 'BAJA', 'CERRADA');
EXEC ibp_esperar_error(q'[DELETE FROM equipos WHERE hostname = 'server-dmz']', -20401);
DELETE FROM equipos WHERE id_equipo = 9999;

COMMIT;

DROP PROCEDURE ibp_esperar_error;

-- Estado final (figuras 157 y 158)
COLUMN object_name FORMAT A30
SELECT object_name, object_type, status FROM user_objects
 WHERE object_type IN ('PROCEDURE','TRIGGER','VIEW','JOB') ORDER BY object_type, object_name;

COLUMN trigger_name FORMAT A30
COLUMN triggering_event FORMAT A26
SELECT trigger_name, trigger_type, triggering_event, table_name, status
  FROM user_triggers ORDER BY trigger_name;

SELECT tabla, accion, COUNT(*) AS registros FROM ibp_log_acciones GROUP BY tabla, accion ORDER BY 1,2;
