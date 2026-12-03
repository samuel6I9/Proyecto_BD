-- D3. Operaciones del negocio y vista para Administración.
-- Ejecutar el archivo completo después de 01_ddl.sql y 02_datos.sql.

BEGIN;

-- Una fila por venta, incluso si todavía no tiene pagos.
CREATE OR REPLACE VIEW v_resumen_cobros AS
SELECT v.id_venta,
       c.nombre_completo AS cliente,
       v.fecha_venta,
       v.costo_final,
       COALESCE(SUM(p.monto_pago), 0) AS total_cobrado,
       v.costo_final - COALESCE(SUM(p.monto_pago), 0) AS saldo_pendiente
FROM venta AS v
JOIN cliente AS c ON c.id_cliente = v.id_cliente
LEFT JOIN pago AS p ON p.id_venta = v.id_venta
GROUP BY v.id_venta, c.nombre_completo, v.fecha_venta, v.costo_final;

-- Se conserva la vista y se deshacen únicamente los datos de demostración.
SAVEPOINT demo_d3;

-- Cliente ficticio exclusivo de la demostración.
INSERT INTO cliente (nombre_completo, ci)
VALUES ('Cliente Demo D3', 'CI-DEMO-D3');

-- 1. Cotizar un servicio de embalaje por Bs 800.
INSERT INTO cotizacion (id_cliente, monto_cotizacion)
VALUES ((SELECT id_cliente FROM cliente WHERE ci = 'CI-DEMO-D3'), 800.00);

INSERT INTO cotizacion_servicio (id_cotizacion, id_servicio)
SELECT q.id_cotizacion, s.id_servicio
FROM cotizacion AS q
JOIN cliente AS c ON c.id_cliente = q.id_cliente
CROSS JOIN servicio AS s
WHERE c.ci = 'CI-DEMO-D3' AND s.nombre_servicio = 'Embalaje';

-- Comprobación 1: una cotización pendiente por Bs 800 para Embalaje.
SELECT q.estado AS estado_cotizacion, s.nombre_servicio, q.monto_cotizacion
FROM cotizacion AS q
JOIN cliente AS c ON c.id_cliente = q.id_cliente
JOIN cotizacion_servicio AS cs ON cs.id_cotizacion = q.id_cotizacion
JOIN servicio AS s ON s.id_servicio = cs.id_servicio
WHERE c.ci = 'CI-DEMO-D3';

-- 2. Aceptar la cotización y registrar la venta con su detalle.
UPDATE cotizacion
SET estado = 'aceptada'
WHERE estado = 'pendiente'
  AND id_cliente = (SELECT id_cliente FROM cliente WHERE ci = 'CI-DEMO-D3');

INSERT INTO venta (id_cliente, id_cotizacion, costo_final, id_trabajador)
SELECT q.id_cliente, q.id_cotizacion, q.monto_cotizacion,
       (SELECT id_trabajador FROM trabajador
        WHERE nombre_completo = 'Trabajador Prueba 01' AND cargo = 'Administración')
FROM cotizacion AS q
JOIN cliente AS c ON c.id_cliente = q.id_cliente
WHERE c.ci = 'CI-DEMO-D3' AND q.estado = 'aceptada';

INSERT INTO detalle_venta (id_venta, id_servicio, precio_acordado)
SELECT v.id_venta, cs.id_servicio, v.costo_final
FROM venta AS v
JOIN cliente AS c ON c.id_cliente = v.id_cliente
JOIN cotizacion_servicio AS cs ON cs.id_cotizacion = v.id_cotizacion
WHERE c.ci = 'CI-DEMO-D3';

-- Comprobación 2: cotización aceptada, detalle de Bs 800 y saldo inicial de Bs 800.
SELECT q.estado AS estado_venta_cotizada, s.nombre_servicio, d.precio_acordado,
       r.costo_final, r.total_cobrado AS cobrado_antes, r.saldo_pendiente AS saldo_antes
FROM venta AS v
JOIN cliente AS c ON c.id_cliente = v.id_cliente
JOIN cotizacion AS q ON q.id_cotizacion = v.id_cotizacion
JOIN detalle_venta AS d ON d.id_venta = v.id_venta
JOIN servicio AS s ON s.id_servicio = d.id_servicio
JOIN v_resumen_cobros AS r ON r.id_venta = v.id_venta
WHERE c.ci = 'CI-DEMO-D3';

-- 3. Registrar un adelanto de Bs 300 por QR.
INSERT INTO pago (id_venta, id_metodo, monto_pago, concepto)
SELECT v.id_venta, m.id_metodo, 300.00, 'Adelanto'
FROM venta AS v
JOIN cliente AS c ON c.id_cliente = v.id_cliente
CROSS JOIN metodo_pago AS m
WHERE c.ci = 'CI-DEMO-D3' AND m.nombre_metodo = 'QR';

-- Comprobación 3: un adelanto por QR, Bs 300 cobrados y Bs 500 pendientes.
SELECT m.nombre_metodo, p.monto_pago, r.total_cobrado, r.saldo_pendiente
FROM venta AS v
JOIN cliente AS c ON c.id_cliente = v.id_cliente
JOIN pago AS p ON p.id_venta = v.id_venta
JOIN metodo_pago AS m ON m.id_metodo = p.id_metodo
JOIN v_resumen_cobros AS r ON r.id_venta = v.id_venta
WHERE c.ci = 'CI-DEMO-D3';

ROLLBACK TO SAVEPOINT demo_d3;
COMMIT;

--
--mostra los datos:
SELECT * FROM v_resumen_cobros;