# Versión anterior (archivada)

Primera versión del proyecto: cuatro tablas agregadas e independientes (`clientes`, `categorias`, `peliculas`, `ventas_mensuales`), generadas por los notebooks `01` a `04` y cargadas en Power BI sin relaciones entre sí.

Fue reemplazada por el modelo en estrella de la carpeta principal, porque con tablas agregadas los filtros no se propagan entre gráficos y no se pueden responder preguntas que crucen dimensiones (por ejemplo, país o categoría contra mes).

Se conserva como referencia histórica. Problemas conocidos de esta versión:

- `sql/categorias.sql`: error de tipeo (`rc.tp.pelicula` en lugar de `tp.pelicula`) que impide ejecutarla.
- `sql/clientes.sql` y `sql/categorias.sql`: usan `row_number()`, que desempata al azar cuando hay montos o alquileres iguales.
- `sql/categorias.sql`: el porcentaje sobre el total usa como denominador todos los pagos, incluidos 5 sin alquiler, por lo que suma 99,985 %.
- Los notebooks leen las credenciales desde `.env` (se saneó la contraseña que estaba escrita en el código).
