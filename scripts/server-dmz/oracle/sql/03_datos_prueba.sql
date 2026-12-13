-- =============================================================================
-- 03 · Datos de prueba (empleados ficticios)
-- Ejecutar como IBP_ADMIN_IVANB en FREEPDB1
-- =============================================================================
WHENEVER SQLERROR EXIT ROLLBACK
SHOW USER

INSERT ALL
  INTO departamentos VALUES (10,'Sistemas','DMZ - CPD')
  INTO departamentos VALUES (20,'Recursos Humanos','Planta 1')
  INTO departamentos VALUES (30,'Comercial','Planta 2')
  INTO departamentos VALUES (40,'Direccion','Planta 3')
SELECT * FROM dual;

INSERT ALL
  INTO empleados VALUES (1001,'Ivan','Blanco Moreno','ivanb@site116.local','Administrador de sistemas',DATE '2025-09-15',10)
  INTO empleados VALUES (1002,'Lucia','Garcia Ruiz','lgarcia@site116.local','Tecnica de soporte',DATE '2025-10-01',10)
  INTO empleados VALUES (1003,'Marta','Lopez Sanz','mlopez@site116.local','Responsable RRHH',DATE '2024-03-10',20)
  INTO empleados VALUES (1004,'Carlos','Perez Gil','cperez@site116.local','Comercial',DATE '2025-01-20',30)
  INTO empleados VALUES (1005,'Elena','Martin Diaz','emartin@site116.local','Directora general',DATE '2023-06-01',40)
SELECT * FROM dual;

INSERT ALL
  INTO equipos VALUES (1,'server-dmz','SERVIDOR','10.0.116.1',1001)
  INTO equipos VALUES (2,'router116','RED','10.116.0.1',1001)
  INTO equipos VALUES (3,'CLI-UBU25-IBM','SOBREMESA','10.116.109.51',1004)
  INTO equipos VALUES (4,'CLI-W11-IBM','PORTATIL','10.116.109.50',1003)
  INTO equipos VALUES (5,'PC-DIRECCION','PORTATIL',NULL,1005)
SELECT * FROM dual;

INSERT ALL
  INTO incidencias (id_incidencia,id_equipo,id_tecnico,descripcion,prioridad,estado) VALUES (1,3,1002,'No resuelve DNS interno','MEDIA','CERRADA')
  INTO incidencias (id_incidencia,id_equipo,id_tecnico,descripcion,prioridad,estado) VALUES (2,4,1002,'Actualizacion de Windows pendiente','BAJA','EN CURSO')
  INTO incidencias (id_incidencia,id_equipo,id_tecnico,descripcion,prioridad,estado) VALUES (3,1,1001,'Revisar espacio en volumen oradata','ALTA','ABIERTA')
  INTO incidencias (id_incidencia,id_equipo,id_tecnico,descripcion,prioridad,estado) VALUES (4,5,NULL,'Configurar VPN para teletrabajo','MEDIA','ABIERTA')
SELECT * FROM dual;

COMMIT;

-- Consultas con combinación de tablas por sus claves foráneas
SELECT d.nombre departamento, e.nombre||' '||e.apellidos empleado, e.puesto
  FROM empleados e JOIN departamentos d ON d.id_dpto = e.id_dpto
 ORDER BY d.id_dpto;

SELECT q.hostname, q.tipo, q.ip, e.nombre responsable
  FROM equipos q LEFT JOIN empleados e ON e.id_empleado = q.id_empleado
 ORDER BY q.id_equipo;

SELECT i.id_incidencia id, q.hostname, i.descripcion, i.prioridad, i.estado, NVL(t.nombre,'-') tecnico
  FROM incidencias i
  JOIN equipos q ON q.id_equipo = i.id_equipo
  LEFT JOIN empleados t ON t.id_empleado = i.id_tecnico
 ORDER BY 1;
