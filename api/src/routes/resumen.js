const router = require('express').Router();
const db = require('../db');
const { ah } = require('../util');

// GET /api/resumen?desde=ISO&hasta=ISO
// -> saldo disponible (histórico), totales del periodo y gastos por categoría del periodo
router.get('/', ah(async (req, res) => {
  const now = new Date();
  const desde = req.query.desde || new Date(now.getFullYear(), now.getMonth(), 1).toISOString();
  const hasta = req.query.hasta || new Date(now.getFullYear(), now.getMonth() + 1, 1).toISOString();
  const totales = await db.query(`
    select
      coalesce(sum(monto) filter (where tipo='ingreso'),0)::float as ingresos,
      coalesce(sum(monto) filter (where tipo='gasto'),0)::float   as gastos,
      coalesce(sum(monto) filter (where tipo='ahorro'),0)::float  as ahorrado,
      coalesce(sum(monto) filter (where tipo='ingreso' and fecha >= $1 and fecha < $2),0)::float as ingresos_periodo,
      coalesce(sum(monto) filter (where tipo='gasto'   and fecha >= $1 and fecha < $2),0)::float as gastos_periodo,
      coalesce(sum(monto) filter (where tipo='ahorro'  and fecha >= $1 and fecha < $2),0)::float as ahorrado_periodo
    from movimientos`, [desde, hasta]);
  const t = totales.rows[0];
  const porCategoria = await db.query(`
    select c.id, c.nombre, c.icono, c.color, sum(mv.monto)::float as total
    from movimientos mv join categorias c on c.id = mv.categoria_id
    where mv.tipo = 'gasto' and mv.fecha >= $1 and mv.fecha < $2
    group by c.id order by total desc`, [desde, hasta]);
  res.json({ ...t, disponible: t.ingresos - t.gastos - t.ahorrado, gastos_por_categoria: porCategoria.rows });
}));

module.exports = router;
