import os

import psycopg
from secrets import compare_digest
from decimal import Decimal, InvalidOperation
from flask import Flask, redirect, render_template, request, url_for
from psycopg.rows import dict_row

app = Flask(__name__)

@app.before_request
def proteger_administracion():
    if request.endpoint not in ("administracion", "registrar_pago"):
        return

    clave = os.environ.get("ADMIN_PASSWORD")
    if not clave:
        return "Falta configurar ADMIN_PASSWORD.", 503

    acceso = request.authorization
    if acceso and acceso.type == "basic" and acceso.username == "admin":
        ingresada = acceso.password or ""
        if compare_digest(ingresada.encode("utf-8"), clave.encode("utf-8")):
            return

    return (
        "Ingresá con el usuario de administración.",
        401,
        {"WWW-Authenticate": 'Basic realm="Trans Jimenes", charset="UTF-8"'},
    )

@app.get("/administracion")
def administracion():
    id_cliente = request.args.get("id_cliente", type=int)

    consulta = """
        SELECT r.id_venta, r.cliente, r.fecha_venta, r.costo_final,
               r.total_cobrado, r.saldo_pendiente
        FROM v_resumen_cobros AS r
        JOIN venta AS v ON v.id_venta = r.id_venta
    """

    parametros = ()
    if id_cliente is not None:
        consulta += " WHERE v.id_cliente = %s"
        parametros = (id_cliente,)

    consulta += " ORDER BY r.id_venta"

    with psycopg.connect(os.environ["DATABASE_URL"], row_factory=dict_row) as conexion:
        ventas = conexion.execute(consulta, parametros).fetchall()

        clientes = conexion.execute("""
            SELECT id_cliente, nombre_completo
            FROM cliente
            ORDER BY nombre_completo, id_cliente
        """).fetchall()
        metodos_pago = conexion.execute("""
            SELECT id_metodo, nombre_metodo
            FROM metodo_pago
            ORDER BY nombre_metodo
        """).fetchall()

    return render_template(
        "administracion.html",
        ventas=ventas,
        clientes=clientes,
        id_cliente=id_cliente,
        metodos_pago=metodos_pago
    )

@app.post("/administracion/pagos")
def registrar_pago():
    id_venta = request.form.get("id_venta", type=int)
    id_metodo = request.form.get("id_metodo", type=int)

    if id_venta is None or id_metodo is None:
        return "Seleccioná una venta y un método de pago.", 400

    try:
        monto = Decimal(request.form.get("monto_pago", ""))
    except InvalidOperation:
        return "Ingresá un monto válido.", 400

    if not monto.is_finite() or monto <= 0 or monto.as_tuple().exponent < -2:
        return "El monto debe ser positivo y tener como máximo dos decimales.", 400

    with psycopg.connect(os.environ["DATABASE_URL"], row_factory=dict_row) as conexion:
        venta = conexion.execute(
            "SELECT id_cliente FROM venta WHERE id_venta = %s FOR UPDATE",
            (id_venta,)
        ).fetchone()

        if venta is None:
            return "La venta seleccionada no existe.", 400

        resumen = conexion.execute(
            "SELECT saldo_pendiente FROM v_resumen_cobros WHERE id_venta = %s",
            (id_venta,)
        ).fetchone()

        if monto > resumen["saldo_pendiente"]:
            return "El monto supera el saldo pendiente de esta venta.", 400

        pago = conexion.execute("""
            INSERT INTO pago (id_venta, id_metodo, monto_pago)
            SELECT %s, id_metodo, %s
            FROM metodo_pago
            WHERE id_metodo = %s
            RETURNING id_pago
        """, (id_venta, monto, id_metodo)).fetchone()

        if pago is None:
            return "El método de pago seleccionado no existe.", 400

    return redirect(url_for("administracion", id_cliente=venta["id_cliente"]), code=303)