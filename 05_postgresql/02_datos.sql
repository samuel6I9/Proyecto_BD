--datos
BEGIN;
--1 .-	Clientes, trabajadores, servicios y métodos de pago
INSERT INTO cliente (nombre_completo, ci, nit, credito_autorizado)
VALUES
    ('Cliente Prueba 01', 'CI-PRUEBA-01', NULL, false),
    ('Cliente Prueba 02', 'CI-PRUEBA-02', NULL, false),
    ('Cliente Prueba 03', 'CI-PRUEBA-03', 'NIT-PRUEBA-03', true),
    ('Cliente Prueba 04', 'CI-PRUEBA-04', NULL, false),
    ('Cliente Prueba 05', NULL, 'NIT-PRUEBA-05', true),
    ('Cliente Prueba 06', 'CI-PRUEBA-06', NULL, false),
    ('Cliente Prueba 07', 'CI-PRUEBA-07', NULL, false),
    ('Cliente Prueba 08', 'CI-PRUEBA-08', NULL, false),
    ('Cliente Prueba 09', NULL, 'NIT-PRUEBA-09', true),
    ('Cliente Prueba 10', 'CI-PRUEBA-10', NULL, false),
    ('Cliente Prueba 11', 'CI-PRUEBA-11', NULL, false),
    ('Cliente Prueba 12', 'CI-PRUEBA-12', 'NIT-PRUEBA-12', true),
    ('Cliente Prueba 13', 'CI-PRUEBA-13', NULL, false),
    ('Cliente Prueba 14', 'CI-PRUEBA-14', NULL, false),
    ('Cliente Prueba 15', 'CI-PRUEBA-15', NULL, false);

INSERT INTO trabajador (nombre_completo, cargo)
VALUES
    ('Trabajador Prueba 01', 'Administración'),
    ('Trabajador Prueba 02', 'Administración'),
    ('Trabajador Prueba 03', 'Administración');

INSERT INTO servicio (nombre_servicio, tipo_servicio)
VALUES
    ('Transporte de carga', 'principal'),
    ('Embalaje', 'adicional'),
    ('Estibaje', 'adicional'),
    ('Desempaquetado', 'adicional'),
    ('Grúa', 'adicional'),
    ('Montacargas', 'adicional');

INSERT INTO metodo_pago (nombre_metodo)
VALUES
    ('Efectivo'),
    ('Transferencia bancaria'),
    ('QR');

--2 .-	Teléfonos, correos, cotizaciones y servicios cotizados

INSERT INTO cliente_telefono (id_cliente, telefono)
SELECT c.id_cliente, datos.telefono
FROM (
    VALUES
        ('Cliente Prueba 01', '00000001'),
        ('Cliente Prueba 01', '00000002'),
        ('Cliente Prueba 02', '00000003'),
        ('Cliente Prueba 03', '00000004'),
        ('Cliente Prueba 05', '00000005')
) AS datos(nombre_cliente, telefono)
JOIN cliente AS c ON c.nombre_completo = datos.nombre_cliente;


INSERT INTO cliente_correo (id_cliente, correo)
SELECT c.id_cliente, datos.correo
FROM (
    VALUES
        ('Cliente Prueba 01', 'cliente01@example.com'),
        ('Cliente Prueba 01', 'cliente01.alterno@example.com'),
        ('Cliente Prueba 03', 'cliente03@example.com'),
        ('Cliente Prueba 05', 'cliente05@example.com')
) AS datos(nombre_cliente, correo)
JOIN cliente AS c ON c.nombre_completo = datos.nombre_cliente;


WITH datos (cliente_numero, fecha, urgente, estado, monto, servicios) AS (
    VALUES
        ('01', DATE '2026-09-03', false, 'aceptada',  2800.00, ARRAY['Transporte de carga', 'Embalaje']),
        ('02', DATE '2026-09-06', false, 'aceptada',   450.00, ARRAY['Embalaje']),
        ('03', DATE '2026-09-10', true,  'aceptada',  4800.00, ARRAY['Transporte de carga', 'Estibaje']),
        ('04', DATE '2026-09-12', false, 'aceptada',   800.00, ARRAY['Montacargas']),
        ('05', DATE '2026-09-18', false, 'aceptada',  3600.00, ARRAY['Transporte de carga', 'Montacargas']),
        ('06', DATE '2026-10-02', false, 'aceptada',  2100.00, ARRAY['Transporte de carga']),
        ('07', DATE '2026-10-05', true,  'aceptada',  1500.00, ARRAY['Grúa']),
        ('08', DATE '2026-10-09', false, 'aceptada',  3200.00, ARRAY['Transporte de carga', 'Desempaquetado']),
        ('09', DATE '2026-10-15', false, 'aceptada',   650.00, ARRAY['Estibaje']),
        ('10', DATE '2026-10-20', true,  'aceptada',  5400.00, ARRAY['Transporte de carga']),
        ('11', DATE '2026-11-03', false, 'aceptada',  3900.00, ARRAY['Transporte de carga', 'Embalaje']),
        ('12', DATE '2026-11-06', false, 'aceptada',   850.00, ARRAY['Montacargas']),
        ('13', DATE '2026-11-10', false, 'aceptada',  2600.00, ARRAY['Transporte de carga']),
        ('14', DATE '2026-11-18', false, 'aceptada',   350.00, ARRAY['Desempaquetado']),
        ('01', DATE '2026-11-24', true,  'aceptada',  6100.00, ARRAY['Transporte de carga', 'Estibaje']),
        ('15', DATE '2026-11-25', false, 'pendiente', 2300.00, ARRAY['Transporte de carga']),
        ('15', DATE '2026-11-27', false, 'rechazada',  950.00, ARRAY['Grúa']),
        ('06', DATE '2026-11-30', true,  'pendiente', 4200.00, ARRAY['Transporte de carga', 'Embalaje'])
),
cotizaciones_nuevas AS (
    INSERT INTO cotizacion (
        id_cliente, fecha_cotizacion, urgencia, estado, monto_cotizacion
    )
    SELECT c.id_cliente, d.fecha, d.urgente, d.estado, d.monto
    FROM datos AS d
    JOIN cliente AS c ON c.nombre_completo = 'Cliente Prueba ' || d.cliente_numero
    RETURNING id_cotizacion, id_cliente, fecha_cotizacion
)
INSERT INTO cotizacion_servicio (id_cotizacion, id_servicio)
SELECT cn.id_cotizacion, s.id_servicio
FROM cotizaciones_nuevas AS cn
JOIN cliente AS c ON c.id_cliente = cn.id_cliente
JOIN datos AS d ON c.nombre_completo = 'Cliente Prueba ' || d.cliente_numero
               AND d.fecha = cn.fecha_cotizacion
JOIN servicio AS s ON s.nombre_servicio = ANY (d.servicios);

--3 .-	Ventas, detalles, cargas y pagos

-- Cada fila representa una de las 15 cotizaciones aceptadas del paso 2.
CREATE TEMP TABLE casos_paso3 (
    numero integer PRIMARY KEY,
    cliente text NOT NULL,
    fecha_cotizacion date NOT NULL,
    trabajador text NOT NULL,
    costo_final numeric(12,2) NOT NULL,
    es_credito boolean NOT NULL,
    estado_entrega text,
    precio_adicional numeric(12,2)
) ON COMMIT DROP;

-- precio_adicional se usa cuando la venta combina transporte y otro servicio.
INSERT INTO casos_paso3 VALUES
    ( 1, '01', '2026-09-03', '01', 2800, false, 'entregada',   400),
    ( 2, '02', '2026-09-06', '02',  450, false, NULL,          NULL),
    ( 3, '03', '2026-09-10', '03', 4800, true,  'entregada',   600),
    ( 4, '04', '2026-09-12', '01',  800, false, NULL,          NULL),
    ( 5, '05', '2026-09-18', '02', 3600, true,  'entregada',   700),
    ( 6, '06', '2026-10-02', '03', 1950, false, 'entregada',   NULL),
    ( 7, '07', '2026-10-05', '01', 1500, false, NULL,          NULL),
    ( 8, '08', '2026-10-09', '02', 3200, false, 'entregada',   350),
    ( 9, '09', '2026-10-15', '03',  650, true,  NULL,          NULL),
    (10, '10', '2026-10-20', '01', 5600, false, 'entregada',   NULL),
    (11, '11', '2026-11-03', '02', 3900, false, 'entregada',   500),
    (12, '12', '2026-11-06', '03',  850, true,  NULL,          NULL),
    (13, '13', '2026-11-10', '01', 2600, false, 'entregada',   NULL),
    (14, '14', '2026-11-18', '02',  350, false, NULL,          NULL),
    (15, '01', '2026-11-24', '03', 6100, false, 'en tránsito', 800);

-- Vinculamos cada caso con los IDs reales de tu base.
CREATE TEMP VIEW cotizaciones_paso3 AS
SELECT caso.*, cot.id_cotizacion, cot.id_cliente
FROM casos_paso3 AS caso
JOIN cliente AS c
    ON c.nombre_completo = 'Cliente Prueba ' || caso.cliente
JOIN cotizacion AS cot
    ON cot.id_cliente = c.id_cliente
   AND cot.fecha_cotizacion = caso.fecha_cotizacion
   AND cot.estado = 'aceptada';

-- 3.1 VENTAS
-- Para estos ejemplos, la venta se confirma un día después de cotizar.
INSERT INTO venta (
    id_cliente, id_cotizacion, fecha_venta, costo_final,
    es_credito, estado_entrega, fecha_entrega, id_trabajador
)
SELECT
    c.id_cliente,
    c.id_cotizacion,
    c.fecha_cotizacion + 1,
    c.costo_final,
    c.es_credito,
    c.estado_entrega,
    CASE WHEN c.estado_entrega = 'entregada'
         THEN c.fecha_cotizacion + 4 END,
    t.id_trabajador
FROM cotizaciones_paso3 AS c
JOIN trabajador AS t
    ON t.nombre_completo = 'Trabajador Prueba ' || c.trabajador;

CREATE TEMP VIEW ventas_paso3 AS
SELECT c.*, v.id_venta, v.fecha_venta
FROM cotizaciones_paso3 AS c
JOIN venta AS v ON v.id_cotizacion = c.id_cotizacion;

-- 3.2 DETALLES
-- Ejemplo del caso 1: transporte 2400 + embalaje 400 = venta 2800.
INSERT INTO detalle_venta (
    id_venta, id_servicio, precio_acordado, fecha_programada
)
SELECT
    v.id_venta,
    s.id_servicio,
    CASE
        WHEN v.precio_adicional IS NULL THEN v.costo_final
        WHEN s.nombre_servicio = 'Transporte de carga'
            THEN v.costo_final - v.precio_adicional
        ELSE v.precio_adicional
    END,
    v.fecha_venta + 1
FROM ventas_paso3 AS v
JOIN cotizacion_servicio AS cs ON cs.id_cotizacion = v.id_cotizacion
JOIN servicio AS s ON s.id_servicio = cs.id_servicio;

-- 3.3 CARGAS
-- Para estas filas de prueba usamos kilogramos y metros cúbicos.
-- NULL indica que esa medida no se registró.
INSERT INTO carga (
    id_cotizacion, id_venta, contenido, unidades, peso, volumen,
    localidad_origen, departamento_origen, direccion_origen,
    localidad_destino, departamento_destino, direccion_destino
)
SELECT
    v.id_cotizacion, v.id_venta, d.contenido, d.unidades, d.peso, d.volumen,
    d.origen, d.dep_origen, d.dir_origen,
    d.destino, d.dep_destino, d.dir_destino
FROM (
    VALUES
    (1, 'Cajas con ropa',       12,  96, NULL, 'Santa Cruz de la Sierra', 'Santa Cruz', '5to anillo',  'Santa Cruz de la Sierra', 'Santa Cruz', '7mo anillo'),
    (1, 'Muebles de dormitorio', 3, NULL, 4.8, 'Santa Cruz de la Sierra', 'Santa Cruz', '5to anillo',  'Santa Cruz de la Sierra', 'Santa Cruz', '7mo anillo'),
    (3, 'Repuestos mecánicos',   8, 420, NULL, 'La Paz', 'La Paz', 'Zona Pura Pura', 'Cochabamba', 'Cochabamba', 'Zona central'),
    (3, 'Herramientas',          4, 110, NULL, 'La Paz', 'La Paz', 'Zona Pura Pura', 'Cochabamba', 'Cochabamba', 'Zona central'),
    (5, 'Equipos de taller',     2, 640,  3.2, 'Cochabamba', 'Cochabamba', 'Av. Blanco Galindo', 'Santa Cruz de la Sierra', 'Santa Cruz', 'Parque Industrial'),
    (6, 'Cajas de libros',      20, 300, NULL, 'La Paz', 'La Paz', 'Zona Sopocachi', 'El Alto', 'La Paz', 'Ciudad Satélite'),
    (8, 'Electrodomésticos',     4, 180,  3.5, 'Santa Cruz de la Sierra', 'Santa Cruz', 'Barrio Equipetrol', 'Cochabamba', 'Cochabamba', 'Zona norte'),
    (8, 'Cajas de cocina',       6,  54, NULL, 'Santa Cruz de la Sierra', 'Santa Cruz', 'Barrio Equipetrol', 'Cochabamba', 'Cochabamba', 'Zona norte'),
    (10, 'Maquinaria',           1, 980,  5.0, 'El Alto', 'La Paz', 'Zona Senkata', 'Santa Cruz de la Sierra', 'Santa Cruz', 'Parque Industrial'),
    (11, 'Escritorios',          5, NULL, 6.0, 'Cochabamba', 'Cochabamba', 'Zona central', 'La Paz', 'La Paz', 'Zona Miraflores'),
    (11, 'Sillas de oficina',   10,  85,  2.5, 'Cochabamba', 'Cochabamba', 'Zona central', 'La Paz', 'La Paz', 'Zona Miraflores'),
    (13, 'Material impreso',    15, 225, NULL, 'Santa Cruz de la Sierra', 'Santa Cruz', 'Av. Beni', 'Montero', 'Santa Cruz', 'Zona central'),
    (15, 'Archivadores',         4, 140,  3.2, 'La Paz', 'La Paz', 'Zona central', 'Santa Cruz de la Sierra', 'Santa Cruz', 'Av. Alemana'),
    (15, 'Cajas de archivo',    18, 216, NULL, 'La Paz', 'La Paz', 'Zona central', 'Santa Cruz de la Sierra', 'Santa Cruz', 'Av. Alemana'),
    (15, 'Estanterías',          3, NULL, 4.5, 'La Paz', 'La Paz', 'Zona central', 'Santa Cruz de la Sierra', 'Santa Cruz', 'Av. Alemana')
) AS d(numero, contenido, unidades, peso, volumen,
       origen, dep_origen, dir_origen, destino, dep_destino, dir_destino)
JOIN ventas_paso3 AS v ON v.numero = d.numero;

-- 3.4 PAGOS
-- "dias" indica cuántos días después de la venta se hizo el pago.
INSERT INTO pago (id_venta, id_metodo, monto_pago, fecha_pago, concepto)
SELECT v.id_venta, m.id_metodo, d.monto, v.fecha_venta + d.dias, d.concepto
FROM (
    VALUES
        ( 1, 'Efectivo',                 800, 0, 'Adelanto'),
        ( 1, 'Transferencia bancaria',  2000, 3, 'Pago de saldo'),
        ( 2, 'QR',                       450, 0, 'Pago total'),
        ( 3, 'Transferencia bancaria',  1800, 2, 'Pago parcial'),
        ( 4, 'Efectivo',                 800, 0, 'Pago total'),
        ( 6, 'QR',                      1950, 0, 'Pago total'),
        ( 7, 'Transferencia bancaria',  1500, 0, 'Pago total'),
        ( 8, 'Efectivo',                3200, 0, 'Pago total'),
        ( 9, 'QR',                       650, 7, 'Cancelación del crédito'),
        (10, 'Transferencia bancaria',  5600, 0, 'Pago total'),
        (11, 'Transferencia bancaria',  3900, 0, 'Pago total'),
        (12, 'Efectivo',                 350, 1, 'Pago parcial'),
        (13, 'QR',                      2600, 0, 'Pago total'),
        (14, 'Efectivo',                 350, 0, 'Pago total'),
        (15, 'Transferencia bancaria',  6100, 0, 'Pago total')
) AS d(numero, metodo, monto, dias, concepto)
JOIN ventas_paso3 AS v ON v.numero = d.numero
JOIN metodo_pago AS m ON m.nombre_metodo = d.metodo;

DROP VIEW ventas_paso3;
DROP VIEW cotizaciones_paso3;

--4.- 	Solicitudes y guías de transporte

-- 4.1 Solicitudes de transporte
INSERT INTO solicitud_transporte (
    id_venta, nro_solicitud, fecha_solicitud,
    observaciones, remitente, consignatario
)
SELECT
    v.id_venta,
    d.nro_solicitud,
    v.fecha_venta,
    d.observaciones,
    d.remitente,
    d.consignatario
FROM (
    VALUES
        ('01', DATE '2026-09-04', 'RC-2026-001',
         'Mudanza del 5to al 7mo anillo. Proteger los muebles.',
         'María Rojas', 'María Rojas'),

        ('03', DATE '2026-09-11', 'RC-2026-002',
         'Envío urgente de repuestos y herramientas.',
         'Taller Andino', 'Taller Central'),

        ('05', DATE '2026-09-19', 'RC-2026-003',
         'Coordinar montacargas para los equipos de taller.',
         'Equipos del Valle', 'Taller Oriente'),

        ('06', DATE '2026-10-03', 'RC-2026-004',
         NULL,
         'Librería Altura', 'Biblioteca del Sur'),

        ('08', DATE '2026-10-10', 'RC-2026-005',
         'Desempaquetar los electrodomésticos al llegar.',
         'Daniela Vargas', 'Luis Vargas'),

        ('10', DATE '2026-10-21', 'RC-2026-006',
         'Coordinar la recepción de la maquinaria en el parque industrial.',
         'Maquinaria Altiplano', 'Industrias del Este'),

        ('11', DATE '2026-11-04', 'RC-2026-007',
         'Embalar los escritorios antes del retiro.',
         'Oficinas del Valle', 'Sucursal Miraflores'),

        ('13', DATE '2026-11-11', 'RC-2026-008',
         NULL,
         'Imprenta Norte', 'Distribuidora Montero'),

        ('01', DATE '2026-11-25', 'RC-2026-009',
         'Entregar las tres cargas juntas.',
         'María Rojas', 'Archivo Central')
) AS d(cliente_numero, fecha_venta, nro_solicitud,
       observaciones, remitente, consignatario)
JOIN cliente AS c
    ON c.nombre_completo = 'Cliente Prueba ' || d.cliente_numero
JOIN venta AS v
    ON v.id_cliente = c.id_cliente
   AND v.fecha_venta = d.fecha_venta
WHERE EXISTS (
    SELECT 1
    FROM detalle_venta AS dv
    JOIN servicio AS s ON s.id_servicio = dv.id_servicio
    WHERE dv.id_venta = v.id_venta
      AND s.nombre_servicio = 'Transporte de carga'
)
ON CONFLICT (id_venta) DO NOTHING;

-- 4.2 Guías de transporte
-- El número de R.C. permite encontrar la solicitud correspondiente.
INSERT INTO guia_transporte (
    id_solicitud, nro_guia, fecha_guia, remitente, consignatario
)
SELECT
    st.id_solicitud,
    d.nro_guia,
    d.fecha_guia,
    st.remitente,
    st.consignatario
FROM (
    VALUES
        ('RC-2026-001', 'GT-2026-001', DATE '2026-09-04'),
        ('RC-2026-002', 'GT-2026-002', DATE '2026-09-11'),
        ('RC-2026-003', 'GT-2026-003', DATE '2026-09-20'),
        ('RC-2026-004', 'GT-2026-004', DATE '2026-10-04'),
        ('RC-2026-005', 'GT-2026-005', DATE '2026-10-11'),
        ('RC-2026-006', 'GT-2026-006', DATE '2026-10-21'),
        ('RC-2026-007', 'GT-2026-007', DATE '2026-11-05'),
        ('RC-2026-008', 'GT-2026-008', DATE '2026-11-12'),
        ('RC-2026-009', 'GT-2026-009', DATE '2026-11-25')
) AS d(nro_solicitud, nro_guia, fecha_guia)
JOIN solicitud_transporte AS st
    ON st.nro_solicitud = d.nro_solicitud
ON CONFLICT (id_solicitud) DO NOTHING;

COMMIT;

--NNNNN
-- 5. Ventas adicionales para comprobar las consultas con datos de prueba.
-- Si los datos originales ya se cargaron, ejecutar desde este BEGIN.

BEGIN;
CREATE TEMP TABLE casos_extra (
    nro_solicitud text PRIMARY KEY,
    cliente_numero text NOT NULL,
    trabajador_numero text NOT NULL,
    fecha_venta date NOT NULL,
    costo numeric(12,2) NOT NULL,
    estado_entrega text,
    contenido text NOT NULL
) ON COMMIT DROP;

INSERT INTO casos_extra VALUES
    ('RC-2026-010', '01', '01', DATE '2026-12-02', 1200, 'entregada',  'Cajas de ropa'),
    ('RC-2026-011', '01', '02', DATE '2026-12-04', 1600, 'entregada',  'Muebles de oficina'),
    ('RC-2026-012', '07', '03', DATE '2026-12-08',  900, NULL,         'Paquetes de archivo'),
    ('RC-2026-013', '14', '01', DATE '2026-12-10', 1100, NULL,         'Cajas de cocina'),
    ('RC-2026-014', '05', '02', DATE '2026-12-12', 1500, 'en tránsito', 'Repuestos embalados');

-- Excluir los casos que ya se cargaron, usando su número de solicitud.
DELETE FROM casos_extra AS e
USING solicitud_transporte AS st
WHERE st.nro_solicitud = e.nro_solicitud;

INSERT INTO cotizacion (id_cliente, fecha_cotizacion, estado, monto_cotizacion)
SELECT c.id_cliente, e.fecha_venta - 1, 'aceptada', e.costo
FROM casos_extra AS e
JOIN cliente AS c ON c.nombre_completo = 'Cliente Prueba ' || e.cliente_numero;

CREATE TEMP VIEW cotizaciones_extra AS
SELECT e.*, c.id_cliente, cot.id_cotizacion
FROM casos_extra AS e
JOIN cliente AS c ON c.nombre_completo = 'Cliente Prueba ' || e.cliente_numero
JOIN cotizacion AS cot ON cot.id_cliente = c.id_cliente
    AND cot.fecha_cotizacion = e.fecha_venta - 1
    AND cot.estado = 'aceptada';

INSERT INTO cotizacion_servicio (id_cotizacion, id_servicio)
SELECT e.id_cotizacion, s.id_servicio
FROM cotizaciones_extra AS e
JOIN servicio AS s ON s.nombre_servicio = 'Transporte de carga';

INSERT INTO venta (
    id_cliente, id_cotizacion, fecha_venta, costo_final, estado_entrega,
    fecha_entrega, autorizacion_retiro, id_trabajador
)
SELECT e.id_cliente, e.id_cotizacion, e.fecha_venta, e.costo, e.estado_entrega,
    CASE WHEN e.estado_entrega = 'entregada' THEN e.fecha_venta + 2 END,
    true, t.id_trabajador
FROM cotizaciones_extra AS e
JOIN trabajador AS t
    ON t.nombre_completo = 'Trabajador Prueba ' || e.trabajador_numero;

CREATE TEMP VIEW ventas_extra AS
SELECT e.*, v.id_venta
FROM cotizaciones_extra AS e
JOIN venta AS v ON v.id_cotizacion = e.id_cotizacion;

INSERT INTO detalle_venta (id_venta, id_servicio, precio_acordado, fecha_programada)
SELECT e.id_venta, cs.id_servicio, e.costo, e.fecha_venta + 1
FROM ventas_extra AS e
JOIN cotizacion_servicio AS cs ON cs.id_cotizacion = e.id_cotizacion;

INSERT INTO carga (
    id_cotizacion, id_venta, contenido, unidades,
    localidad_origen, departamento_origen, direccion_origen,
    localidad_destino, departamento_destino, direccion_destino
)
SELECT e.id_cotizacion, e.id_venta, e.contenido, 4,
    'Santa Cruz de la Sierra', 'Santa Cruz', '5to anillo',
    'Cochabamba', 'Cochabamba', 'Zona central'
FROM ventas_extra AS e;

INSERT INTO solicitud_transporte (
    id_venta, nro_solicitud, fecha_solicitud, remitente, consignatario
)
SELECT e.id_venta, e.nro_solicitud, e.fecha_venta,
    'Cliente Prueba ' || e.cliente_numero, 'Destinatario ' || e.nro_solicitud
FROM ventas_extra AS e;

-- Las solicitudes 012 y 013 siguen pendientes de recojo y no tienen guía.
INSERT INTO guia_transporte (
    id_solicitud, nro_guia, fecha_guia, remitente, consignatario
)
SELECT st.id_solicitud, replace(e.nro_solicitud, 'RC-', 'GT-'),
    e.fecha_venta + 1, st.remitente, st.consignatario
FROM ventas_extra AS e
JOIN solicitud_transporte AS st ON st.id_venta = e.id_venta
WHERE e.estado_entrega IS NOT NULL;

INSERT INTO pago (id_venta, id_metodo, monto_pago, fecha_pago, concepto)
SELECT e.id_venta, m.id_metodo, p.monto, e.fecha_venta + p.dias, p.concepto
FROM (
    VALUES
        ('RC-2026-010', 'QR',                   1200, 0, 'Pago total'),
        ('RC-2026-011', 'Efectivo',              500, 0, 'Adelanto'),
        ('RC-2026-011', 'Transferencia bancaria', 1100, 2, 'Pago de saldo'),
        ('RC-2026-014', 'QR',                    600, 0, 'Pago parcial')
) AS p(nro_solicitud, metodo, monto, dias, concepto)
JOIN ventas_extra AS e ON e.nro_solicitud = p.nro_solicitud
JOIN metodo_pago AS m ON m.nombre_metodo = p.metodo;

DROP VIEW ventas_extra;
DROP VIEW cotizaciones_extra;

COMMIT;

--COMPROBACION DE Q SE GUARDARON LOS DATOS
/*
--1.- 	Clientes, trabajadores, servicios y métodos de pago

SELECT 'cliente' AS tabla, COUNT(*) AS filas FROM cliente
UNION ALL
SELECT 'trabajador', COUNT(*) FROM trabajador
UNION ALL
SELECT 'servicio', COUNT(*) FROM servicio
UNION ALL
SELECT 'metodo_pago', COUNT(*) FROM metodo_pago;

--2 .-	Teléfonos, correos, cotizaciones y servicios cotizados

SELECT estado, COUNT(*) AS cantidad
FROM cotizacion
GROUP BY estado
ORDER BY estado;
--
SELECT COUNT(*) AS servicios_cotizados
FROM cotizacion_servicio;
--
SELECT
    (SELECT COUNT(*) FROM cliente_telefono) AS telefonos,
    (SELECT COUNT(*) FROM cliente_correo) AS correos;

--3.- 	Ventas, detalles, cargas y pagos

SELECT
    (SELECT COUNT(*) FROM venta)         AS ventas,
    (SELECT COUNT(*) FROM detalle_venta) AS detalles,
    (SELECT COUNT(*) FROM carga)         AS cargas,
    (SELECT COUNT(*) FROM pago)          AS pagos;

--4.-	Solicitudes y guías de transporte
SELECT
    (SELECT COUNT(*) FROM venta)                AS ventas,
    (SELECT COUNT(*) FROM solicitud_transporte) AS solicitudes,
    (SELECT COUNT(*) FROM guia_transporte)      AS guias;
*/