# DVD Rental: análisis de ventas con la base Sakila

Proyecto de análisis de datos de punta a punta: partí de la base de ejemplo **Sakila** (MySQL), armé un modelo analítico con SQL y Python, y construí un dashboard en **Power BI** con modelo en estrella y medidas en DAX. El dashboard responde preguntas de negocio sobre facturación, clientes y catálogo de películas.

![Resumen ejecutivo](docs/img/01_resumen.png)

## Qué contiene

- **Extracción y modelado (SQL + Python):** 3 consultas SQL y un notebook que las ejecuta, valida los datos y exporta los CSV.
- **Modelo en estrella (Power BI):** una tabla de hechos con una fila por alquiler y dos dimensiones, más una tabla de calendario y una tabla de medidas.
- **Dashboard de 4 páginas:** Resumen, Clientes, Películas y Evolución, con filtros sincronizados y navegación.

**Stack:** MySQL · Python (pandas, SQLAlchemy, PyMySQL) · Power Query (M) · DAX · Power BI Desktop

## Flujo de datos

```
MySQL (Sakila) ──► sql/*.sql ──► notebooks/01_modelo_estrella.ipynb ──► data/processed/*.csv ──► Power BI
```

## Estructura del repositorio

```
├── README.md
├── requirements.txt
├── .env.example              # plantilla de credenciales (copiar a .env)
├── sql/
│   ├── fact_alquileres.sql   # una fila por alquiler
│   ├── dim_clientes.sql      # clientes con ciudad y país
│   └── dim_peliculas.sql     # catálogo completo con categoría
├── notebooks/
│   └── 01_modelo_estrella.ipynb   # ejecuta las consultas, valida y exporta
├── data/processed/           # CSV que consume Power BI
├── dashboard/
│   └── dvd_rental_dashboard.pbix
├── docs/img/                 # capturas del dashboard
└── archive/                  # versión anterior (ver archive/README.md)
```

## Modelo de datos

| Tabla | Tipo | Grano | Filas |
|---|---|---|---|
| `fact_alquileres` | Hechos | 1 alquiler (con su pago) | 16.044 |
| `dim_clientes` | Dimensión | 1 cliente | 599 |
| `dim_peliculas` | Dimensión | 1 película del catálogo | 1.000 |
| `Calendario` | Dimensión (DAX) | 1 día | 304 |
| `Metricas` | Tabla de medidas | – | 13 medidas |

Relaciones (todas de uno a varios, con filtro en un solo sentido, de la dimensión hacia los hechos): `dim_clientes[id_cliente]`, `dim_peliculas[id_pelicula]` y `Calendario[Date]` hacia `fact_alquileres`.

**Cálculos en DAX:** facturación, alquileres, ticket promedio, clientes activos, gasto por cliente, aporte al total, variación contra el mes anterior, alquileres y facturación por película. Columnas calculadas en clientes: gasto total, nivel (Bronce < $100, Plata hasta $150, Oro más de $150), ranking y segmento (Top 10 %, Top 25 %, Resto). Columna calculada en películas: rotación.

## Cómo reproducirlo

1. Instalar MySQL y cargar la base **Sakila** (script oficial).
2. Crear el entorno e instalar dependencias:
   ```
   python -m venv .venv
   .venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. Copiar `.env.example` a `.env` y completar usuario y contraseña de MySQL.
4. Ejecutar `notebooks/01_modelo_estrella.ipynb`. Valida los datos y genera los 3 CSV en `data/processed/`.
5. Abrir `dashboard/dvd_rental_dashboard.pbix`, ir a **Transformar datos → Administrar parámetros** y cambiar `RutaBase` por la ruta completa de tu carpeta `data\processed\` (terminada en `\`). Luego **Actualizar**.

## Preguntas de negocio que responde el dashboard

| Página | Pregunta | Gráfico |
|---|---|---|
| Resumen | ¿Cuánto se facturó y cómo se reparte por categoría? | Tarjetas y barras por categoría |
| Resumen | ¿Qué películas, clientes y países generan más ingresos? | Top 10 películas, Top 10 clientes, Top 5 países |
| Clientes | ¿Cuántos clientes hay en cada nivel y cuánto aporta cada uno? | Clientes y aporte por nivel |
| Clientes | ¿Qué tan concentrado está el ingreso? | Aporte por segmento (Top 10 %, Top 25 %, Resto) |
| Clientes | ¿De qué países vienen los clientes? | Top 10 países por cantidad de clientes |
| Clientes | ¿Cuándo se incorporaron los clientes? | Nuevos clientes por mes |
| Clientes | ¿Alquilar más implica gastar más? | Dispersión alquileres vs. gasto, por nivel |
| Películas | ¿Coinciden las más rentables con las más alquiladas? | Top 10 por facturación y por alquileres |
| Películas | ¿El precio influye en la demanda? | Alquileres y facturación por película, según precio |
| Películas | ¿Qué clasificación rinde más y cuántas películas rotan poco? | Facturación por clasificación y rotación |
| Evolución | ¿Cómo evolucionan facturación, alquileres y ticket promedio? | Seis gráficos mensuales |
| Evolución | ¿Cuánto gasta en promedio cada cliente por mes? | Gasto promedio por cliente |

## Hallazgos principales

- **La facturación está muy concentrada en el tiempo:** julio y agosto de 2005 suman el 77,8 % del total ($67.406,56).
- **El precio casi no afecta la demanda:** las películas de $4,99 se alquilan prácticamente igual que las de $0,99 (16,5 vs. 17,3 alquileres por película), pero facturan 2,5 veces más por película ($102,96 vs. $40,31).
- **El ingreso está repartido entre los clientes:** el 10 % que más gasta aporta el 14,1 % de la facturación, y el nivel Plata concentra el 62,5 %.
- **El crecimiento de mayo a agosto se explica por volumen:** el ticket promedio se mantiene entre $4,17 y $4,23.
- **42 de las 1.000 películas** no tienen copias en inventario y nunca se alquilaron.
- **India (60 clientes, $6.628) y China (53 clientes, $5.799)** lideran en clientes y en facturación.

## Calidad de datos y decisiones técnicas

- El notebook valida unicidad de claves, integridad referencial y conciliación contra una consulta independiente (alquileres y facturación) antes de exportar.
- Se excluyen 5 pagos sin alquiler asociado ($9,95), por eso el total es $67.406,56 y no $67.416,51.
- Los rankings usan empates compartidos (no se desempata al azar).
- Las credenciales de la base van en `.env`, que no se versiona.

## Limitaciones

- Sakila es una base de ejemplo: el período es corto (24/05/2005 a 14/02/2006), sin datos entre septiembre de 2005 y enero de 2006.
- **Febrero de 2006 contiene un solo día de datos** (14/02/2006), por lo que su caída no es comparable con el resto.
- No hay datos de costos, así que no se analiza rentabilidad.

## Autor

Francisco Bruzzi
