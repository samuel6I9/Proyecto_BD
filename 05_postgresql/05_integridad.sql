-- D2. Integridad en acción.
-- Orden en la misma base de prueba: 01_ddl.sql, 02_datos.sql y, al final, 05_integridad.sql.
-- En pgAdmin, seleccionar y ejecutar un INSERT a la vez.
-- Los tres errores son esperados. Revisar el mensaje de cada prueba.

-- 1. FOREIGN KEY: el identificador -1 no pertenece a un cliente registrado.
INSERT INTO cliente_telefono (id_cliente, telefono)
VALUES (-1, '00000000');

-- 2. CHECK: el cliente debe tener CI, NIT o ambos.
INSERT INTO cliente (nombre_completo)
VALUES ('Cliente sin documento');

-- 3. UNIQUE: CI-PRUEBA-01 ya pertenece al Cliente Prueba 01.
INSERT INTO cliente (nombre_completo, ci)
VALUES ('Cliente con CI duplicado', 'CI-PRUEBA-01');
