-- =============================================================================
-- P03 · Revisión programada de incidencias con DBMS_SCHEDULER
-- Recorre las incidencias no cerradas de prioridad ALTA o sin técnico,
-- deja una línea por cada una y un resumen.
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE ibp_revisar_incidencias AS
  v_total   PLS_INTEGER := 0;
  v_codigo  NUMBER;
  v_msg     VARCHAR2(400);
BEGIN
  FOR r IN (SELECT i.id_incidencia, q.hostname, i.prioridad, i.estado, i.id_tecnico,
                   TRUNC(SYSDATE - i.fecha) + 1 AS dias
              FROM incidencias i JOIN equipos q ON q.id_equipo = i.id_equipo
             WHERE i.estado <> 'CERRADA'
               AND (i.prioridad = 'ALTA' OR i.id_tecnico IS NULL)
             ORDER BY i.id_incidencia)
  LOOP
    INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
    VALUES (USER, SYSDATE, 'INCIDENCIA_PENDIENTE', 'INCIDENCIAS',
            'Incidencia ' || r.id_incidencia || ' en ' || r.hostname || ': ' ||
            r.prioridad || ', ' || r.estado || ', ' || r.dias || ' dia(s), ' ||
            NVL2(r.id_tecnico, 'tecnico ' || r.id_tecnico, 'SIN TECNICO'));
    v_total := v_total + 1;
  END LOOP;

  INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
  VALUES (USER, SYSDATE, 'JOB_INCIDENCIAS', 'INCIDENCIAS',
          'Revision completada: ' || v_total || ' incidencia(s) pendiente(s)');
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    v_codigo := SQLCODE;
    v_msg    := SUBSTR(SQLERRM, 1, 400);
    ibp_registrar_error('IBP_REVISAR_INCIDENCIAS', v_codigo, v_msg);
END;
/
SHOW ERRORS PROCEDURE ibp_revisar_incidencias

EXEC ibp_revisar_incidencias;

-- Cada 5 minutos para la demostración; en producción sería cada hora (cap. 24)
BEGIN
  DBMS_SCHEDULER.CREATE_JOB (
    job_name        => 'JOB_IBP_INCIDENCIAS_IVANB',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'IBP_REVISAR_INCIDENCIAS',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=MINUTELY; INTERVAL=5',
    enabled         => TRUE,
    comments        => 'IBP System: incidencias ALTA o sin tecnico pendientes');
END;
/

-- Estado e historial del trabajo
SELECT job_name, state, run_count, failure_count,
       TO_CHAR(last_start_date,'DD/MM HH24:MI:SS') AS ultima,
       TO_CHAR(next_run_date,'DD/MM HH24:MI:SS')   AS proxima
  FROM user_scheduler_jobs WHERE job_name = 'JOB_IBP_INCIDENCIAS_IVANB';

SELECT TO_CHAR(log_date,'DD/MM HH24:MI:SS') AS ejecucion, status, error#
  FROM user_scheduler_job_run_details
 WHERE job_name = 'JOB_IBP_INCIDENCIAS_IVANB' ORDER BY log_date;

COLUMN detalle FORMAT A75
SELECT TO_CHAR(fecha_hora,'DD/MM HH24:MI:SS') AS fecha_hora, accion, detalle
  FROM ibp_log_acciones WHERE accion IN ('INCIDENCIA_PENDIENTE','JOB_INCIDENCIAS') ORDER BY id_accion;

-- Para pasar a producción (cada hora):
-- EXEC DBMS_SCHEDULER.SET_ATTRIBUTE('JOB_IBP_INCIDENCIAS_IVANB','repeat_interval','FREQ=HOURLY; INTERVAL=1');
