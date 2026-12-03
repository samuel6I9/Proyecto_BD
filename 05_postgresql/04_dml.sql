-- D1. Demostración de INSERT, UPDATE y DELETE en la tabla cliente.
-- El mismo filtro permite seguir al cliente de prueba en los seis SELECT(1*1).

BEGIN;--inicia una transacción que te permitirá realizar modificaciones sin guardarlas definitivamente.

-- INSERT: comprobar que el cliente todavía no existe.
SELECT ci, nombre_completo, direccion
FROM cliente
WHERE ci = 'CI-DEMO-D1';

INSERT INTO cliente (nombre_completo, ci, direccion)
VALUES ('Cliente Demo D1', 'CI-DEMO-D1', '5to anillo, Santa Cruz');

-- INSERT: comprobar que el cliente quedó registrado.
SELECT ci, nombre_completo, direccion
FROM cliente
WHERE ci = 'CI-DEMO-D1';

-- UPDATE: ver la dirección inicial.
SELECT ci, nombre_completo, direccion
FROM cliente
WHERE ci = 'CI-DEMO-D1';

UPDATE cliente
SET direccion = '7mo anillo, Santa Cruz'
WHERE ci = 'CI-DEMO-D1';

-- UPDATE: comprobar el cambio de dirección.
SELECT ci, nombre_completo, direccion
FROM cliente
WHERE ci = 'CI-DEMO-D1';

-- DELETE: comprobar qué cliente se va a eliminar.
SELECT ci, nombre_completo, direccion
FROM cliente
WHERE ci = 'CI-DEMO-D1';

DELETE FROM cliente
WHERE ci = 'CI-DEMO-D1';

-- DELETE: comprobar que el cliente ya no aparece.
SELECT ci, nombre_completo, direccion
FROM cliente
WHERE ci = 'CI-DEMO-D1';

-- Cerrar la práctica sin guardar los cambios de la transacción.
ROLLBACK;
