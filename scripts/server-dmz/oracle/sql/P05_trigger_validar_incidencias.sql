-- =============================================================================
-- P05 · Reglas de negocio de las incidencias (BEFORE INSERT OR UPDATE)
--   1. Sin prioridad -> ALTA para SERVIDOR y RED, MEDIA para el resto
--   2. Fecha futura -> rechazo (-20201)
--   3. Cerrar sin técnico -> rechazo (-20202)
--   4. Reabrir una incidencia cerrada -> rechazo (-20203)
-- Cada rechazo queda en IBP_LOG_ERRORES (transacción autónoma).
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON

CREATE OR REPLACE TRIGGER trg_ibp_validar_incidencias
BEFORE INSERT OR UPDATE ON incidencias
FOR EACH ROW
DECLARE
  v_tipo  equipos.tipo%TYPE;
  v_op    VARCHAR2(6);
BEGIN
  IF INSERTING THEN v_op := 'INSERT'; ELSE v_op := 'UPDATE'; END IF;

  -- Regla 1: sin prioridad -> se asigna según el tipo de equipo
  IF :NEW.prioridad IS NULL THEN
    SELECT tipo INTO v_tipo FROM equipos WHERE id_equipo = :NEW.id_equipo;
    IF v_tipo IN ('SERVIDOR','RED') THEN
      :NEW.prioridad := 'ALTA';
    ELSE
      :NEW.prioridad := 'MEDIA';
    END IF;
  END IF;

  -- Regla 2: la fecha no puede ser futura
  IF :NEW.fecha > SYSDATE THEN
    ibp_registrar_error('TRG_IBP_VALIDAR_INCIDENCIAS', -20201,
      v_op || ' rechazado: fecha futura ' || TO_CHAR(:NEW.fecha,'DD/MM/YYYY'));
    RAISE_APPLICATION_ERROR(-20201, 'La fecha de la incidencia no puede ser futura');
  END IF;

  -- Regla 3: no se puede cerrar una incidencia sin técnico
  IF :NEW.estado = 'CERRADA' AND :NEW.id_tecnico IS NULL THEN
    ibp_registrar_error('TRG_IBP_VALIDAR_INCIDENCIAS', -20202,
      v_op || ' rechazado: incidencia ' || NVL(TO_CHAR(:NEW.id_incidencia),'nueva') || ' cerrada sin tecnico');
    RAISE_APPLICATION_ERROR(-20202, 'No se puede cerrar una incidencia sin tecnico asignado');
  END IF;

  -- Regla 4: una incidencia cerrada no se reabre; se registra una nueva
  IF UPDATING AND :OLD.estado = 'CERRADA' AND :NEW.estado <> 'CERRADA' THEN
    ibp_registrar_error('TRG_IBP_VALIDAR_INCIDENCIAS', -20203,
      v_op || ' rechazado: intento de reabrir la incidencia ' || :OLD.id_incidencia);
    RAISE_APPLICATION_ERROR(-20203, 'Una incidencia cerrada no se reabre: registre una nueva');
  END IF;
END;
/
SHOW ERRORS TRIGGER trg_ibp_validar_incidencias
