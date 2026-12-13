-- =============================================================================
-- P06 · Auditoría de altas, cambios y bajas de empleados y equipos
-- En las modificaciones solo se anotan los campos que cambian (antes -> después).
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON

CREATE OR REPLACE TRIGGER trg_ibp_audit_empleados
AFTER INSERT OR UPDATE OR DELETE ON empleados
FOR EACH ROW
DECLARE
  v_det VARCHAR2(400);
  PROCEDURE campo(p_nombre VARCHAR2, p_old VARCHAR2, p_new VARCHAR2) IS
  BEGIN
    IF NVL(p_old,'~') <> NVL(p_new,'~') THEN
      v_det := SUBSTR(v_det || p_nombre || ' ' || NVL(p_old,'-') || ' -> ' || NVL(p_new,'-') || '; ', 1, 400);
    END IF;
  END;
BEGIN
  IF INSERTING THEN
    v_det := 'Alta ' || :NEW.id_empleado || ' ' || :NEW.nombre || ' ' || :NEW.apellidos;
    INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
    VALUES (USER, SYSDATE, 'INSERT', 'EMPLEADOS', v_det);
  ELSIF UPDATING THEN
    v_det := 'Empleado ' || :OLD.id_empleado || ' (' || :OLD.nombre || '): ';
    campo('nombre',    :OLD.nombre,    :NEW.nombre);
    campo('apellidos', :OLD.apellidos, :NEW.apellidos);
    campo('email',     :OLD.email,     :NEW.email);
    campo('puesto',    :OLD.puesto,    :NEW.puesto);
    campo('id_dpto',   TO_CHAR(:OLD.id_dpto), TO_CHAR(:NEW.id_dpto));
    INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
    VALUES (USER, SYSDATE, 'UPDATE', 'EMPLEADOS', v_det);
  ELSE
    v_det := 'Baja ' || :OLD.id_empleado || ' ' || :OLD.nombre || ' ' || :OLD.apellidos;
    INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
    VALUES (USER, SYSDATE, 'DELETE', 'EMPLEADOS', v_det);
  END IF;
END;
/
SHOW ERRORS TRIGGER trg_ibp_audit_empleados

CREATE OR REPLACE TRIGGER trg_ibp_audit_equipos
AFTER INSERT OR UPDATE OR DELETE ON equipos
FOR EACH ROW
DECLARE
  v_det VARCHAR2(400);
  PROCEDURE campo(p_nombre VARCHAR2, p_old VARCHAR2, p_new VARCHAR2) IS
  BEGIN
    IF NVL(p_old,'~') <> NVL(p_new,'~') THEN
      v_det := SUBSTR(v_det || p_nombre || ' ' || NVL(p_old,'-') || ' -> ' || NVL(p_new,'-') || '; ', 1, 400);
    END IF;
  END;
BEGIN
  IF INSERTING THEN
    v_det := 'Alta equipo ' || :NEW.id_equipo || ' ' || :NEW.hostname || ' (' || :NEW.tipo || ')';
    INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
    VALUES (USER, SYSDATE, 'INSERT', 'EQUIPOS', v_det);
  ELSIF UPDATING THEN
    v_det := 'Equipo ' || :OLD.hostname || ': ';
    campo('hostname',    :OLD.hostname, :NEW.hostname);
    campo('tipo',        :OLD.tipo,     :NEW.tipo);
    campo('IP',          :OLD.ip,       :NEW.ip);
    campo('responsable', TO_CHAR(:OLD.id_empleado), TO_CHAR(:NEW.id_empleado));
    INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
    VALUES (USER, SYSDATE, 'UPDATE', 'EQUIPOS', v_det);
  ELSE
    v_det := 'Baja equipo ' || :OLD.id_equipo || ' ' || :OLD.hostname;
    INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
    VALUES (USER, SYSDATE, 'DELETE', 'EQUIPOS', v_det);
  END IF;
END;
/
SHOW ERRORS TRIGGER trg_ibp_audit_equipos
