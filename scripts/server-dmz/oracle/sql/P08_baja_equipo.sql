-- =============================================================================
-- P08 · Baja controlada de equipos (BEFORE DELETE)
-- La FK de INCIDENCIAS hacia EQUIPOS no tiene ON DELETE CASCADE (ORA-02292).
-- En lugar de activar la cascada, que borraría incidencias abiertas sin aviso:
--   - con incidencias sin cerrar -> la baja se rechaza (-20401)
--   - con solo incidencias cerradas -> se borra el historial, se registra y se da de baja
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON

CREATE OR REPLACE TRIGGER trg_ibp_baja_equipo
BEFORE DELETE ON equipos
FOR EACH ROW
DECLARE
  v_abiertas  PLS_INTEGER;
  v_cerradas  PLS_INTEGER;
BEGIN
  SELECT COUNT(CASE WHEN estado <> 'CERRADA' THEN 1 END),
         COUNT(CASE WHEN estado =  'CERRADA' THEN 1 END)
    INTO v_abiertas, v_cerradas
    FROM incidencias WHERE id_equipo = :OLD.id_equipo;

  IF v_abiertas > 0 THEN
    ibp_registrar_error('TRG_IBP_BAJA_EQUIPO', -20401,
      'Baja rechazada: ' || :OLD.hostname || ' tiene ' || v_abiertas || ' incidencia(s) sin cerrar');
    RAISE_APPLICATION_ERROR(-20401, 'El equipo ' || :OLD.hostname || ' tiene ' ||
                            v_abiertas || ' incidencia(s) sin cerrar');
  END IF;

  DELETE FROM incidencias WHERE id_equipo = :OLD.id_equipo;

  INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
  VALUES (USER, SYSDATE, 'BAJA EQUIPO', 'EQUIPOS',
          'Equipo ' || :OLD.id_equipo || ' ' || :OLD.hostname || ': ' ||
          v_cerradas || ' incidencia(s) cerrada(s) eliminada(s) del historial');
END;
/
SHOW ERRORS TRIGGER trg_ibp_baja_equipo
