const router = require('express').Router();
const db = require('../db');
const { ah, HttpError, requireFields } = require('../util');

const TIPOS = ['gasto', 'ingreso'];

router.get('/', ah(async (req, res) => {
  const { tipo } = req.query;
  const { rows } = tipo
    ? await db.query('select * from categorias where tipo = $1 order by nombre', [tipo])
    : await db.query('select * from categorias order by tipo, nombre');
  res.json(rows);
}));

router.get('/:id', ah(async (req, res) => {
  const { rows } = await db.query('select * from categorias where id = $1', [req.params.id]);
  if (!rows.length) throw new HttpError(404, 'Categoría no encontrada');
  res.json(rows[0]);
}));

router.post('/', ah(async (req, res) => {
  requireFields(req.body, ['nombre', 'tipo']);
  const { nombre, icono = 'category', color = '#F2A65A', tipo } = req.body;
  if (!TIPOS.includes(tipo)) throw new HttpError(400, 'tipo debe ser gasto o ingreso');
  const { rows } = await db.query(
    'insert into categorias (nombre, icono, color, tipo) values ($1,$2,$3,$4) returning *',
    [nombre.trim(), icono, color, tipo]);
  res.status(201).json(rows[0]);
}));

router.put('/:id', ah(async (req, res) => {
  requireFields(req.body, ['nombre', 'tipo']);
  const { nombre, icono = 'category', color = '#F2A65A', tipo } = req.body;
  if (!TIPOS.includes(tipo)) throw new HttpError(400, 'tipo debe ser gasto o ingreso');
  const { rows } = await db.query(
    'update categorias set nombre=$1, icono=$2, color=$3, tipo=$4 where id=$5 returning *',
    [nombre.trim(), icono, color, tipo, req.params.id]);
  if (!rows.length) throw new HttpError(404, 'Categoría no encontrada');
  res.json(rows[0]);
}));

router.delete('/:id', ah(async (req, res) => {
  const { rowCount } = await db.query('delete from categorias where id = $1', [req.params.id]);
  if (!rowCount) throw new HttpError(404, 'Categoría no encontrada');
  res.status(204).end();
}));

module.exports = router;
