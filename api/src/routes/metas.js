const router = require('express').Router();
const db = require('../db');
const { ah, HttpError, requireFields, positiveNumber } = require('../util');

// Cada meta devuelve cuánto se ha ahorrado (suma de movimientos tipo "ahorro")
const SELECT = `
  select m.id, m.nombre, m.icono, m.monto_objetivo::float as monto_objetivo,
         to_char(m.fecha_limite, 'YYYY-MM-DD') as fecha_limite, m.creado_en,
         coalesce(sum(mv.monto), 0)::float as ahorrado,
         least(100, round(coalesce(sum(mv.monto), 0) * 100 / m.monto_objetivo))::int as porcentaje
  from metas m
  left join movimientos mv on mv.meta_id = m.id and mv.tipo = 'ahorro'`;

router.get('/', ah(async (req, res) => {
  const { rows } = await db.query(`${SELECT} group by m.id order by m.creado_en`);
  res.json(rows);
}));

router.get('/:id', ah(async (req, res) => {
  const { rows } = await db.query(`${SELECT} where m.id = $1 group by m.id`, [req.params.id]);
  if (!rows.length) throw new HttpError(404, 'Meta no encontrada');
  res.json(rows[0]);
}));

router.post('/', ah(async (req, res) => {
  requireFields(req.body, ['nombre', 'monto_objetivo']);
  const { nombre, icono = 'savings', fecha_limite = null } = req.body;
  const objetivo = positiveNumber(req.body.monto_objetivo, 'monto_objetivo');
  const { rows } = await db.query(
    'insert into metas (nombre, icono, monto_objetivo, fecha_limite) values ($1,$2,$3,$4) returning id',
    [nombre.trim(), icono, objetivo, fecha_limite || null]);
  const full = await db.query(`${SELECT} where m.id = $1 group by m.id`, [rows[0].id]);
  res.status(201).json(full.rows[0]);
}));

router.put('/:id', ah(async (req, res) => {
  requireFields(req.body, ['nombre', 'monto_objetivo']);
  const { nombre, icono = 'savings', fecha_limite = null } = req.body;
  const objetivo = positiveNumber(req.body.monto_objetivo, 'monto_objetivo');
  const { rowCount } = await db.query(
    'update metas set nombre=$1, icono=$2, monto_objetivo=$3, fecha_limite=$4 where id=$5',
    [nombre.trim(), icono, objetivo, fecha_limite || null, req.params.id]);
  if (!rowCount) throw new HttpError(404, 'Meta no encontrada');
  const full = await db.query(`${SELECT} where m.id = $1 group by m.id`, [req.params.id]);
  res.json(full.rows[0]);
}));

router.delete('/:id', ah(async (req, res) => {
  const { rowCount } = await db.query('delete from metas where id = $1', [req.params.id]);
  if (!rowCount) throw new HttpError(404, 'Meta no encontrada');
  res.status(204).end();
}));

module.exports = router;
