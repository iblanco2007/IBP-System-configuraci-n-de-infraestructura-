-- =============================================================================
-- P01 · Tablas de registro y procedimiento de registro de errores
-- Ejecutar como IBP_ADMIN_IVANB en FREEPDB1. Todo es aditivo: no modifica
-- ni borra ninguna tabla de las prácticas anteriores.
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON
SELECT USER AS usuario, SYS_CONTEXT('USERENV','CON_NAME') AS pdb,
       TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') AS momento FROM dual;

-- Registro de actividad (auditoría, job y DDL)
CREATE TABLE ibp_log_acciones (
  id_accion   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usuario     VARCHAR2(128) NOT NULL,
  fecha_hora  DATE          NOT NULL,
  accion      VARCHAR2(30)  NOT NULL,
  tabla       VARCHAR2(30),
  detalle     VARCHAR2(400)
);

-- Registro de errores e intentos bloqueados
CREATE TABLE ibp_log_errores (
  id_error    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usuario     VARCHAR2(128) NOT NULL,
  fecha_hora  DATE          NOT NULL,
  origen      VARCHAR2(60)  NOT NULL,
  codigo      NUMBER,
  mensaje     VARCHAR2(400)
);

-- Transacción autónoma: el error queda guardado aunque la operación
-- que lo provocó se deshaga.
CREATE OR REPLACE PROCEDURE ibp_registrar_error (
  p_origen  IN VARCHAR2,
  p_codigo  IN NUMBER,
  p_mensaje IN VARCHAR2
) AS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO ibp_log_errores (usuario, fecha_hora, origen, codigo, mensaje)
  VALUES (USER, SYSDATE, SUBSTR(p_origen, 1, 60), p_codigo, SUBSTR(p_mensaje, 1, 400));
  COMMIT;
END;
/
SHOW ERRORS PROCEDURE ibp_registrar_error
