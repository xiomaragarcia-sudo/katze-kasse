require('dotenv').config();
const express = require('express');
const cors = require('cors');
const db = require('./db');

const app = express();
app.use(cors());
app.use(express.json());

app.get('/', (req, res) => res.json({ app: 'Katze Kasse API', version: '1.0.0', estado: 'ok' }));
app.get('/api/health', async (req, res) => {
  try { await db.query('select 1'); res.json({ db: 'ok' }); }
  catch (e) { res.status(500).json({ db: 'error', detalle: e.message }); }
});

app.use('/api/categorias', require('./routes/categorias'));
app.use('/api/metas', require('./routes/metas'));
app.use('/api/movimientos', require('./routes/movimientos'));
app.use('/api/resumen', require('./routes/resumen'));

app.use((req, res) => res.status(404).json({ error: 'Ruta no encontrada' }));
app.use((err, req, res, next) => {
  if (err.status) return res.status(err.status).json({ error: err.message });
  if (err.code === '23503') return res.status(400).json({ error: 'La categoría o meta indicada no existe' });
  if (err.code === '22P02') return res.status(400).json({ error: 'Formato de dato inválido' });
  console.error(err);
  res.status(500).json({ error: 'Error interno del servidor' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Katze Kasse API en http://localhost:${PORT}`));
