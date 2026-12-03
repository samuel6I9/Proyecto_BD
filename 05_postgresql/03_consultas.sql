-- C-01. ¿Qué cotizaciones siguen pendientes?
-- Esperadas: 2, las del 25 y 30 de noviembre.
SELECT id_cotizacion, id_cliente, fecha_cotizacion, monto_cotizacion
FROM cotizacion
WHERE estado = 'pendiente'
ORDER BY fecha_cotizacion, id_cotizacion;

-- C-02. ¿Qué ventas hice a crédito?
-- Esperadas: 4, los casos 3, 5, 9 y 12 del script de datos.
SELECT *
FROM venta
WHERE es_credito = true
ORDER BY fecha_venta;

-- C-03. ¿Qué servicios adicionales ofrecemos?
-- Esperadas: 5 servicios adicionales de los 6 registrados.
SELECT id_servicio, nombre_servicio
FROM servicio
WHERE tipo_servicio = 'adicional'
ORDER BY nombre_servicio, id_servicio;

-- C-04. ¿Qué teléfonos tienen registrados los clientes?
-- Esperadas: 5 filas, una por cada teléfono registrado.
SELECT
    c1.nombre_completo AS cliente,
    c2.telefono
FROM cliente AS c1
JOIN cliente_telefono AS c2 
	ON c1.id_cliente = c2.id_cliente
ORDER BY c1.id_cliente, c2.telefono;

-- C-05. ¿Qué trabajador registró cada venta y a qué cliente?
-- Esperadas: 20, una por cada venta registrada.
SELECT
    v1.id_venta,
    v1.fecha_venta,
    t.nombre_completo AS trabajador,
    c.nombre_completo AS cliente
FROM venta AS v1
JOIN trabajador AS t 
	ON v1.id_trabajador = t.id_trabajador
JOIN cliente AS c 
	ON v1.id_cliente = c.id_cliente
ORDER BY v1.fecha_venta, v1.id_venta;

-- C-06. ¿Qué solicitudes de transporte siguen sin guía?
-- Resultado esperado: 2 filas. Las solicitudes RC-2026-012 y RC-2026-013 siguen sin guía.
SELECT st.nro_solicitud, st.fecha_solicitud
FROM solicitud_transporte AS st
LEFT JOIN guia_transporte AS g 
	ON g.id_solicitud = st.id_solicitud
WHERE g.id_guia IS NULL;

-- C-07. ¿Cuál es el número R.C. asociado a cada guía?
-- Esperadas: 12, una por cada guía registrada.
SELECT g.nro_guia, st.nro_solicitud AS nro_rc, g.fecha_guia
FROM guia_transporte AS g
JOIN solicitud_transporte AS st 
	ON g.id_solicitud = st.id_solicitud
ORDER BY g.nro_guia;

-- C-08. ¿Cuánto dinero cobré por mes?
-- Resultado esperado: 4 filas. Hay cobros en septiembre, octubre, noviembre y diciembre de 2026.
SELECT
    DATE_TRUNC('month', p.fecha_pago::timestamp)::date AS mes,
    SUM(p.monto_pago) AS total_cobrado
FROM pago AS p
JOIN metodo_pago AS m 
	ON p.id_metodo = m.id_metodo
WHERE LOWER(BTRIM(m.nombre_metodo)) <> 'intercambio de servicios'
GROUP BY 1
ORDER BY mes;

-- C-09. ¿Cuáles son los servicios más contratados?
-- Esperadas: 6, todos los servicios aparecen en el detalle de alguna venta.
SELECT
    s.id_servicio,
    s.nombre_servicio,
    COUNT(DISTINCT dv.id_venta) AS ventas_con_servicio
FROM servicio AS s
JOIN detalle_venta AS dv 
	ON s.id_servicio = dv.id_servicio
GROUP BY s.id_servicio, s.nombre_servicio
ORDER BY 3 DESC, s.nombre_servicio, s.id_servicio;

-- C-10. ¿Quiénes son mis clientes habituales?
-- Resultado esperado: 1 fila. Solo el Cliente Prueba 01 tiene tres despachos con entrega confirmada.
SELECT
    c.id_cliente,
    c.nombre_completo,
    COUNT(*) AS despachos_entregados
FROM cliente AS c
JOIN venta AS v 
	ON c.id_cliente = v.id_cliente
JOIN solicitud_transporte AS st 
	ON v.id_venta = st.id_venta
WHERE v.estado_entrega = 'entregada'
  AND v.fecha_entrega IS NOT NULL
GROUP BY c.id_cliente, c.nombre_completo
HAVING COUNT(*) >= 3
ORDER BY despachos_entregados DESC, c.id_cliente;

-- C-11. ¿Qué ventas recibieron más de un abono?
-- Resultado esperado: 2 filas. Las ventas del Cliente Prueba 01 del 4 de septiembre y del 4 de diciembre recibieron dos pagos cada una.
SELECT v.id_venta, v.id_cliente, v.fecha_venta, v.costo_final
FROM venta AS v
WHERE (
    SELECT COUNT(*)
    FROM pago AS p
    WHERE p.id_venta = v.id_venta
	) > 1
ORDER BY v.fecha_venta;

-- C-12. ¿Qué cotizaciones superaron el monto promedio de su mismo mes?
-- Resultado esperado: 10 filas. Superan el promedio de su mes tres cotizaciones de septiembre, dos de octubre, tres de noviembre y dos de diciembre.
SELECT c.id_cotizacion, c.id_cliente, c.fecha_cotizacion, c.monto_cotizacion
FROM cotizacion AS c
WHERE c.monto_cotizacion > (
    SELECT AVG(c1.monto_cotizacion)
    FROM cotizacion AS c1
    WHERE DATE_TRUNC('month', c1.fecha_cotizacion::timestamp)
        = DATE_TRUNC('month', c.fecha_cotizacion::timestamp)
)
ORDER BY c.fecha_cotizacion;

-- Consulta adicional solicitada por el dueño (Acta 1, P7).
-- C-13. ¿Cuánto me debe cada cliente?
-- Resultado esperado: 5 filas. Los clientes de prueba 03, 05, 07, 12 y 14 tienen saldo pendiente.
SELECT
    c.id_cliente,
    c.nombre_completo,
    SUM(v.costo_final - COALESCE(p.total_pagado, 0)) AS saldo_pendiente
FROM cliente AS c
JOIN venta AS v 
	ON v.id_cliente = c.id_cliente
LEFT JOIN (
    SELECT id_venta, SUM(monto_pago) AS total_pagado
    FROM pago
    GROUP BY id_venta
) AS p 
	ON p.id_venta = v.id_venta
WHERE v.costo_final > COALESCE(p.total_pagado, 0)
GROUP BY c.id_cliente, c.nombre_completo
ORDER BY saldo_pendiente DESC;
