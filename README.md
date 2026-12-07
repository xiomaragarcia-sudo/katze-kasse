# Katze Kasse 🐱💶

**Katze Kasse** (en alemán, "la caja del gato") es una app móvil de **gastos personales y alcancía** hecha en **Flutter**. Consume una **API REST propia (Node.js + Express)** y guarda los datos en **PostgreSQL (Supabase)**.

> Laboratorio S15-S16 · Aplicaciones Móviles Multiplataforma · TECSUP

## Integrantes

| Integrante | Sección | GitHub |
|---|---|---|
| Xiomara Garcia | A | [@xiomaragarcia-sudo](https://github.com/xiomaragarcia-sudo) |
| Ederd Carrasco Oscco | B | [@eder3105](https://github.com/eder3105) |

## Capturas

| Splash | Hoy | Alcancía |
|---|---|---|
| ![](docs/capturas/01_splash.jpg) | ![](docs/capturas/02_hoy.jpg) | ![](docs/capturas/04_alcancia_billetes.jpg) |

| Metas | Resumen | Nuevo movimiento |
|---|---|---|
| ![](docs/capturas/06_metas.jpg) | ![](docs/capturas/10_resumen.jpg) | ![](docs/capturas/14_movimiento_gasto.jpg) |

## Funcionalidades

- **Movimientos (CRUD):** registrar, listar por día, editar y eliminar ingresos y gastos (deslizar para borrar).
- **Alcancía:** se tocan billetes ilustrados (S/10, S/20, S/50, S/100, S/200) con multiplicador x1/x5/x10. Se apilan con animación y se depositan en una meta.
- **Metas de ahorro (CRUD):** nombre, monto objetivo, fecha límite e icono. La API calcula el progreso (% ahorrado) y la app muestra el historial de depósitos.
- **Categorías (CRUD):** de gastos e ingresos, con color e icono.
- **Resumen mensual:** ingresos, gastos, ahorro y gráfico de dona de gastos por categoría.

## Arquitectura

```
Flutter (app/)  ──HTTP/JSON──►  API REST Node + Express (api/)  ──SQL──►  PostgreSQL en Supabase
```

```
katze_kasse/
├── api/                  # API REST
│   ├── src/index.js      # servidor Express
│   ├── src/routes/       # categorias, metas, movimientos, resumen
│   └── sql/              # schema.sql y seed.sql
└── app/                  # App Flutter
    └── lib/
        ├── core/         # tema, formatos
        ├── data/         # modelos y cliente HTTP (api.dart)
        ├── widgets/      # gatito, billete, componentes
        └── screens/      # pantallas
```

## Endpoints de la API

| Método | Ruta | Descripción |
|---|---|---|
| GET | `/api/movimientos?desde=&hasta=&tipo=&meta_id=` | Lista movimientos con filtros |
| GET | `/api/movimientos/:id` | Obtiene un movimiento |
| POST | `/api/movimientos` | Crea un movimiento (`ingreso`, `gasto` o `ahorro`) |
| PUT | `/api/movimientos/:id` | Edita un movimiento |
| DELETE | `/api/movimientos/:id` | Elimina un movimiento |
| GET/POST | `/api/metas` | Lista (con `ahorrado` y `porcentaje`) / crea metas |
| GET/PUT/DELETE | `/api/metas/:id` | Obtiene / edita / elimina una meta |
| GET/POST | `/api/categorias` | Lista / crea categorías |
| GET/PUT/DELETE | `/api/categorias/:id` | Obtiene / edita / elimina una categoría |
| GET | `/api/resumen?desde=&hasta=` | Saldo disponible, totales y gastos por categoría |
| GET | `/api/health` | Verifica la conexión con la base de datos |

## Base de datos

- `categorias` (id, nombre, icono, color, tipo)
- `metas` (id, nombre, icono, monto_objetivo, fecha_limite)
- `movimientos` (id, tipo, monto, categoria_id → categorias, meta_id → metas, nota, fecha)

Un movimiento de tipo `ahorro` siempre pertenece a una meta. El progreso de cada meta es la suma de sus ahorros.

## Cómo ejecutar

### API
```bash
cd api
npm install
cp .env.example .env    # colocar el DATABASE_URL de Supabase
npm start               # http://localhost:3000
```
Para crear las tablas, ejecutar `sql/schema.sql` y luego `sql/seed.sql` en el SQL Editor de Supabase.

### App
```bash
cd app
flutter pub get
# Emulador con la API local:
flutter run
# Con la API desplegada:
flutter run --dart-define=API_URL=https://<tu-api>.onrender.com
```

## Tecnologías

Flutter 3.50 · Dart · http · fl_chart · intl · Node.js · Express · pg · PostgreSQL (Supabase)
