-- =============================================================================
-- P02 · ibp_buscar_equipo: muestra un equipo y su responsable con control de
-- excepciones (NO_DATA_FOUND y OTHERS) y registro del error.
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE ibp_buscar_equipo (p_id_equipo IN equipos.id_equipo%TYPE) AS
  v_hostname   equipos.hostname%TYPE;
  v_tipo       equipos.tipo%TYPE;
  v_ip         equipos.ip%TYPE;
  v_resp       VARCHAR2(110);
  v_codigo     NUMBER;
  v_msg        VARCHAR2(400);
BEGIN
  SELECT q.hostname, q.tipo, q.ip, NVL(e.nombre || ' ' || e.apellidos, 'sin responsable')
    INTO v_hostname, v_tipo, v_ip, v_resp
    FROM equipos q
    LEFT JOIN empleados e ON e.id_empleado = q.id_empleado
   WHERE q.id_equipo = p_id_equipo;

  DBMS_OUTPUT.PUT_LINE('Equipo ' || p_id_equipo || ': ' || v_hostname || ' (' || v_tipo ||
                       ', IP ' || NVL(v_ip, '-') || ') - responsable: ' || v_resp);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    v_codigo := SQLCODE;
    v_msg    := 'No existe el equipo ' || p_id_equipo || ' -> ' || SQLERRM;
    ibp_registrar_error('IBP_BUSCAR_EQUIPO', v_codigo, v_msg);
    DBMS_OUTPUT.PUT_LINE('No existe ningun equipo con ID ' || p_id_equipo ||
                         '. Incidencia registrada en IBP_LOG_ERRORES.');
  WHEN OTHERS THEN
    v_codigo := SQLCODE;
    v_msg    := SUBSTR(SQLERRM, 1, 400);
    ibp_registrar_error('IBP_BUSCAR_EQUIPO', v_codigo, v_msg);
    DBMS_OUTPUT.PUT_LINE('Error inesperado: ' || v_msg);
END;
/
SHOW ERRORS PROCEDURE ibp_buscar_equipo

-- Pruebas
EXEC ibp_buscar_equipo(1);
EXEC ibp_buscar_equipo(99);

COLUMN origen FORMAT A18
COLUMN mensaje FORMAT A60
SELECT id_error, TO_CHAR(fecha_hora,'DD/MM/YYYY HH24:MI:SS') AS fecha_hora, origen, codigo, mensaje
  FROM ibp_log_errores ORDER BY id_error;
