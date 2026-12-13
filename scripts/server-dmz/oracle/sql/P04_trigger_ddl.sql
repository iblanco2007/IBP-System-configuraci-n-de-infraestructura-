-- =============================================================================
-- P04 · Disparador de sistema: registra cualquier CREATE, ALTER o DROP
-- del esquema IBP_ADMIN_IVANB.
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SET SERVEROUTPUT ON

CREATE OR REPLACE TRIGGER trg_ibp_ddl_ivanb
AFTER DDL ON SCHEMA
BEGIN
  INSERT INTO ibp_log_acciones (usuario, fecha_hora, accion, tabla, detalle)
  VALUES (USER, SYSDATE, 'DDL: ' || ORA_SYSEVENT, SUBSTR(ORA_DICT_OBJ_NAME, 1, 30),
          ORA_DICT_OBJ_TYPE || ' ' || ORA_DICT_OBJ_OWNER || '.' || ORA_DICT_OBJ_NAME);
END;
/
SHOW ERRORS TRIGGER trg_ibp_ddl_ivanb

-- Prueba con una tabla temporal
CREATE TABLE ibp_prueba_ddl (id NUMBER);
ALTER TABLE ibp_prueba_ddl ADD (nota VARCHAR2(30));
DROP TABLE ibp_prueba_ddl PURGE;

COLUMN detalle FORMAT A50
SELECT accion, detalle FROM ibp_log_acciones
 WHERE accion LIKE 'DDL:%' AND tabla = 'IBP_PRUEBA_DDL' ORDER BY id_accion;
