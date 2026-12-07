const router = require('express').Router();
const db = require('../db');
const { ah, HttpError, requireFields, positiveNumber } = require('../util');

const TIPOS = ['ingreso', 'gasto', 'ahorro'];

const SELECT = `
  select mv.id, mv.tipo, mv.monto::float as monto, mv.nota, mv.fecha, mv.creado_en,
         mv.categoria_id, c.nombre as categoria, c.icono as categoria_icono, c.color as categoria_color,
         mv.meta_id, m.nombre as meta
  from movimientos mv
  left join categorias c on c.id = mv.categoria_id
  left join metas m on m.id = mv.meta_id`;

const validar = (body) => {
  requireFields(body, ['tipo', 'monto']);
  if (!TIPOS.includes(body.tipo)) throw new HttpError(400, 'tipo debe ser ingreso, gasto o ahorro');
  const monto = positiveNumber(body.monto, 'monto');
  if (body.tipo === 'ahorro' && !body.meta_id) throw new HttpError(400, 'Un ahorro necesita meta_id');
  return {
    tipo: body.tipo,
    monto,
    categoria_id: body.tipo === 'ahorro' ? null : body.categoria_id || null,
    meta_id: body.tipo === 'ahorro' ? body.meta_id : null,
    nota: body.nota?.trim() || null,
    fecha: body.fecha || new Date().toISOString(),
  };
};

// GET /api/movimientos?desde=2026-12-07T05:00:00Z&hasta=2026-12-08T05:00:00Z&tipo=gasto&meta_id=1
// desde/hasta son fechas ISO (hasta es exclusivo), así el cliente decide su zona horaria
router.get('/', ah(async (req, res) => {
  const where = [];
  const params = [];
  const { desde, hasta, tipo, meta_id, categoria_id } = req.query;
  if (desde) { params.push(desde); where.push(`mv.fecha >= $${params.length}::timestamptz`); }
  if (hasta) { params.push(hasta); where.push(`mv.fecha < $${params.length}::timestamptz`); }
  if (tipo) { params.push(tipo); where.push(`mv.tipo = $${params.length}`); }
  if (meta_id) { params.push(meta_id); where.push(`mv.meta_id = $${params.length}`); }
  if (categoria_id) { params.push(categoria_id); where.push(`mv.categoria_id = $${params.length}`); }
  const sql = `${SELECT} ${where.length ? 'where ' + where.join(' and ') : ''} order by mv.fecha desc, mv.id desc`;
  const { rows } = await db.query(sql, params);
  res.json(rows);
}));

router.get('/:id', ah(async (req, res) => {
  const { rows } = await db.query(`${SELECT} where mv.id = $1`, [req.params.id]);
  if (!rows.length) throw new HttpError(404, 'Movimiento no encontrado');
  res.json(rows[0]);
}));

router.post('/', ah(async (req, res) => {
  const m = validar(req.body);
  const { rows } = await db.query(
    `insert into movimientos (tipo, monto, categoria_id, meta_id, nota, fecha)
     values ($1,$2,$3,$4,$5,$6) returning id`,
    [m.tipo, m.monto, m.categoria_id, m.meta_id, m.nota, m.fecha]);
  const full = await db.query(`${SELECT} where mv.id = $1`, [rows[0].id]);
  res.status(201).json(full.rows[0]);
}));

router.put('/:id', ah(async (req, res) => {
  const m = validar(req.body);
  const { rowCount } = await db.query(
    `update movimientos set tipo=$1, monto=$2, categoria_id=$3, meta_id=$4, nota=$5, fecha=$6 where id=$7`,
    [m.tipo, m.monto, m.categoria_id, m.meta_id, m.nota, m.fecha, req.params.id]);
  if (!rowCount) throw new HttpError(404, 'Movimiento no encontrado');
  const full = await db.query(`${SELECT} where mv.id = $1`, [req.params.id]);
  res.json(full.rows[0]);
}));

router.delete('/:id', ah(async (req, res) => {
  const { rowCount } = await db.query('delete from movimientos where id = $1', [req.params.id]);
  if (!rowCount) throw new HttpError(404, 'Movimiento no encontrado');
  res.status(204).end();
}));

module.exports = router;
