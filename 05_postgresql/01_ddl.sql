--tablas
BEGIN;

CREATE TABLE cliente (
    id_cliente integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_completo text NOT NULL,
    ci text UNIQUE,
    nit text UNIQUE,
    direccion text,
    credito_autorizado boolean NOT NULL DEFAULT false,

    CONSTRAINT ck_cliente_documento CHECK (
        (ci IS NULL OR btrim(ci) <> '')
        AND (nit IS NULL OR btrim(nit) <> '')
        AND (ci IS NOT NULL OR nit IS NOT NULL)
    )
);

CREATE TABLE cliente_telefono (
    id_cliente integer,
    telefono text,
    PRIMARY KEY (id_cliente, telefono),
    FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE CASCADE
);

CREATE TABLE cliente_correo (
    id_cliente integer REFERENCES cliente (id_cliente) ON DELETE CASCADE,
    correo text,
    PRIMARY KEY (id_cliente, correo)
);

CREATE TABLE trabajador (
    id_trabajador integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_completo text NOT NULL,
    cargo text NOT NULL
);

CREATE TABLE servicio (
    id_servicio integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_servicio text NOT NULL,
    descripcion text,
    tipo_servicio text NOT NULL
);

CREATE TABLE metodo_pago (
    id_metodo integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_metodo text NOT NULL UNIQUE
);

CREATE TABLE cotizacion (
    id_cotizacion integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente integer NOT NULL
        REFERENCES cliente (id_cliente) ON DELETE RESTRICT,
    fecha_cotizacion date NOT NULL DEFAULT CURRENT_DATE,
    urgencia boolean NOT NULL DEFAULT false,
    estado text NOT NULL DEFAULT 'pendiente',
    monto_cotizacion numeric(12,2),

    CONSTRAINT ck_cotizacion_estado
        CHECK (estado IN ('pendiente', 'aceptada', 'rechazada')),

    CONSTRAINT ck_cotizacion_monto
        CHECK (monto_cotizacion >= 0),

    CONSTRAINT uq_cotizacion_cliente
        UNIQUE (id_cotizacion, id_cliente)
);

CREATE TABLE cotizacion_servicio (
    id_cotizacion integer
        REFERENCES cotizacion (id_cotizacion) ON DELETE RESTRICT,
    id_servicio integer
        REFERENCES servicio (id_servicio) ON DELETE RESTRICT,

    PRIMARY KEY (id_cotizacion, id_servicio)
);

CREATE TABLE venta (
    id_venta integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente integer NOT NULL
        REFERENCES cliente (id_cliente) ON DELETE RESTRICT,
    id_cotizacion integer NOT NULL UNIQUE,
    fecha_venta date NOT NULL DEFAULT CURRENT_DATE,
    costo_final numeric(12,2) NOT NULL,
    es_credito boolean NOT NULL DEFAULT false,
    estado_entrega text,
    fecha_entrega date,
    autorizacion_retiro boolean NOT NULL DEFAULT false,
    id_trabajador integer NOT NULL
        REFERENCES trabajador (id_trabajador) ON DELETE RESTRICT,

    CONSTRAINT ck_venta_costo_final
        CHECK (costo_final >= 0),

    CONSTRAINT fk_venta_cotizacion_cliente
        FOREIGN KEY (id_cotizacion, id_cliente)
        REFERENCES cotizacion (id_cotizacion, id_cliente)
        ON DELETE RESTRICT,

    CONSTRAINT uq_venta_cotizacion
        UNIQUE (id_venta, id_cotizacion)
);

CREATE TABLE carga (
    id_carga integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cotizacion integer NOT NULL
        REFERENCES cotizacion (id_cotizacion) ON DELETE RESTRICT,
    id_venta integer,
    volumen numeric(12,3),
    peso numeric(12,3),
    unidades integer,
    contenido text,
    localidad_origen text,
    departamento_origen text,
    direccion_origen text,
    localidad_destino text,
    departamento_destino text,
    direccion_destino text,

    CONSTRAINT ck_carga_volumen_positivo CHECK (volumen > 0),
    CONSTRAINT ck_carga_peso_positivo CHECK (peso > 0),
    CONSTRAINT ck_carga_unidades_positivas CHECK (unidades > 0),

    CONSTRAINT ck_carga_origen_completo CHECK (
        NULLIF(btrim(localidad_origen), '') IS NOT NULL
        AND NULLIF(btrim(departamento_origen), '') IS NOT NULL
        AND NULLIF(btrim(direccion_origen), '') IS NOT NULL
    ),
    CONSTRAINT ck_carga_destino_completo CHECK (
        NULLIF(btrim(localidad_destino), '') IS NOT NULL
        AND NULLIF(btrim(departamento_destino), '') IS NOT NULL
        AND NULLIF(btrim(direccion_destino), '') IS NOT NULL
    ),

    CONSTRAINT fk_carga_venta_cotizacion
        FOREIGN KEY (id_venta, id_cotizacion)
        REFERENCES venta (id_venta, id_cotizacion)
        ON DELETE RESTRICT
);

CREATE TABLE detalle_venta (
    id_detalle integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_venta integer NOT NULL
        REFERENCES venta (id_venta) ON DELETE RESTRICT,
    id_servicio integer NOT NULL
        REFERENCES servicio (id_servicio) ON DELETE RESTRICT,
    precio_acordado numeric(12,2),
    fecha_programada date,

    CONSTRAINT ck_detalle_venta_precio CHECK (precio_acordado >= 0)
);

CREATE TABLE solicitud_transporte (
    id_solicitud integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_venta integer NOT NULL UNIQUE
        REFERENCES venta (id_venta) ON DELETE RESTRICT,
    nro_solicitud text NOT NULL UNIQUE,
    fecha_solicitud date NOT NULL,
    observaciones text,
    remitente text NOT NULL,
    consignatario text NOT NULL
);

CREATE TABLE guia_transporte (
    id_guia integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_solicitud integer NOT NULL UNIQUE
        REFERENCES solicitud_transporte (id_solicitud)
        ON DELETE RESTRICT,
    nro_guia text NOT NULL UNIQUE,
    fecha_guia date NOT NULL,
    remitente text NOT NULL,
    consignatario text NOT NULL
);

CREATE TABLE pago (
    id_pago integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_venta integer NOT NULL
        REFERENCES venta (id_venta) ON DELETE RESTRICT,
    id_metodo integer NOT NULL
        REFERENCES metodo_pago (id_metodo) ON DELETE RESTRICT,
    monto_pago numeric(12,2) NOT NULL,
    fecha_pago date NOT NULL DEFAULT CURRENT_DATE,
    descripcion_intercambio text,
    concepto text,

    CONSTRAINT ck_pago_monto_positivo CHECK (monto_pago > 0)
);

COMMIT;
