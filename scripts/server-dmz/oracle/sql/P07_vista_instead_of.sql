-- =============================================================================
-- P07 · Vista de incidencias abiertas + disparador INSTEAD OF INSERT
-- La vista es un JOIN y no admite INSERT (ORA-01779); el disparador traduce
-- hostname y correo del técnico a sus identificadores e inserta en INCIDENCIAS,
-- donde además actúa la validación de P05.
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON

CREATE OR REPLACE VIEW v_ibp_incidencias_abiertas AS
SELECT i.id_incidencia,
       q.hostname,
       i.descripcion,
       i.prioridad,
       i.estado,
       t.email AS email_tecnico,
       i.fecha
  FROM incidencias i
  JOIN equipos q        ON q.id_equipo   = i.id_equipo
  LEFT JOIN empleados t ON t.id_empleado = i.id_tecnico
 WHERE i.estado <> 'CERRADA';

CREATE OR REPLACE TRIGGER trg_ibp_alta_incidencia_vista
INSTEAD OF INSERT ON v_ibp_incidencias_abiertas
FOR EACH ROW
DECLARE
  v_id_equipo  equipos.id_equipo%TYPE;
  v_id_tecnico empleados.id_empleado%TYPE;
BEGIN
  BEGIN
    SELECT id_equipo INTO v_id_equipo FROM equipos WHERE hostname = :NEW.hostname;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ibp_registrar_error('TRG_IBP_ALTA_INCIDENCIA_VISTA', -20301,
                          'Alta rechazada: no existe el equipo ' || :NEW.hostname);
      RAISE_APPLICATION_ERROR(-20301, 'No existe el equipo ' || :NEW.hostname);
  END;

  IF :NEW.email_tecnico IS NOT NULL THEN
    BEGIN
      SELECT id_empleado INTO v_id_tecnico FROM empleados WHERE email = :NEW.email_tecnico;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        ibp_registrar_error('TRG_IBP_ALTA_INCIDENCIA_VISTA', -20302,
                            'Alta rechazada: no existe el tecnico ' || :NEW.email_tecnico);
        RAISE_APPLICATION_ERROR(-20302, 'No existe el tecnico ' || :NEW.email_tecnico);
    END;
  END IF;

  INSERT INTO incidencias (id_equipo, id_tecnico, descripcion, prioridad, estado)
  VALUES (v_id_equipo, v_id_tecnico, :NEW.descripcion, :NEW.prioridad, NVL(:NEW.estado, 'ABIERTA'));
END;
/
SHOW ERRORS TRIGGER trg_ibp_alta_incidencia_vista
