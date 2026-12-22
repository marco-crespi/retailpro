# RetailPro · Rentabilidad y política de descuentos

**Proyecto integrador final · Carrera de Data Analytics · Coderhouse**

Marco Crespi · [LinkedIn](https://www.linkedin.com/in/marco-crespi-)


RetailPro vende cada año más, pero la ganancia no acompaña. Analicé 9.994 líneas de venta
(2014–2017) para encontrar dónde se pierde el margen y qué política de descuentos debería
adoptar la empresa.

**Stack:** SQL Server (T-SQL) · Power Query (M) · Power BI · DAX

![Dashboard RetailPro](dashboard.png)

---

## Hallazgos

| Hallazgo | Dato |
|---|---|
| Por encima del 20 % de descuento, el margen se vuelve negativo | 20 % → +11,8 % · 30 % → −10,1 % |
| Casi una de cada cinco líneas de venta cierra en pérdida | 1.871 líneas (18,7 %) |
| Los descuentos mayores al 20 % destruyen casi la mitad de la ganancia | −$135.376, el 47 % de la ganancia total |
| La pérdida se concentra en 3 de 17 subcategorías | Tables, Bookcases y Supplies |
| Furniture vende como Technology, pero deja ocho veces menos ganancia | Margen 2,5 % vs. 17,4 % |
| Vender más no resolvió el problema | Ventas +51 % entre 2014 y 2017, margen estable entre 10 % y 13 % |

## Recomendaciones

- **Tope de descuento del 20 %**, con autorización gerencial para excederlo.
- **Revisar los precios de Tables y Bookcases**, no los de toda Furniture: Chairs, Storage y
  Furnishings son rentables.
- **Evaluar la continuidad de Supplies**, cuya pérdida no se compensa con volumen.
- **Seguir el margen como KPI comercial**, junto a la facturación.

**Impacto potencial:** eliminar la pérdida de los descuentos mayores al 20 % sumaría hasta
$135.376 (+47 % sobre la ganancia del período). Es un techo teórico: parte de esos descuentos
puede responder a decisiones estratégicas (captación de cuentas, liquidación de stock), así que
una estimación prudente es capturar entre un tercio y la mitad en el primer año.

---

## Cómo lo hice

### 1. Datos

[Sample - Superstore](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final)
(Kaggle): 9.994 filas, 21 columnas, 2014–2017. Cada fila es un producto dentro de un pedido,
no un pedido completo: `nro_orden` se repite, y por eso la medida *Operaciones* cuenta líneas.

### 2. Limpieza en Power Query

Ocho pasos documentados sobre una consulta base (`datos_limpios`). Tres decisiones evitaron
errores silenciosos:

- **Codificación Windows-1252.** Leído como UTF-8, el archivo corrompía los nombres de producto
  con caracteres especiales.
- **Eliminé el paso automático "Tipo cambiado".** Convertía el código postal a número (perdía los
  ceros iniciales) y truncaba los decimales de los importes.
- **Configuración regional en-US para fechas y números.** Con la configuración argentina, `0.45`
  se leía como `45` y `11/8/2016` como 11 de agosto. En las columnas numéricas lo resolví
  escribiendo el parámetro a mano en el Editor avanzado.

![Pasos de Power Query](power_query.png)

### 3. Modelo estrella

`ventas` (9.994 filas) como tabla de hechos; `clientes` (793) y `productos` (1.862) como
dimensiones, con relaciones 1:N y filtro cruzado único. Las tres tablas son referencias de
`datos_limpios`, que tiene la carga deshabilitada: cualquier corrección en la limpieza se propaga
a las tres. Para los 32 productos con más de un nombre, conservé la primera aparición, un
criterio determinista y reproducible.

![Modelo estrella](modelo_estrella.png)

### 4. Implementación en SQL Server

Implementé el mismo modelo en SQL Server Express:

- Carga del CSV a una tabla `staging_superstore` con todas las columnas como texto, para
  convertir los tipos de forma explícita en lugar de dejarlos al asistente de importación.
- DDL de las tres tablas con PK y FK, y una clave artificial `IDENTITY(1,1)` en `ventas`
  (porque `nro_orden` se repite).
- Deduplicación de dimensiones con `ROW_NUMBER() OVER (PARTITION BY id ORDER BY Row_ID)` y
  conversión de fechas con `CONVERT(DATE, campo, 101)`.
- **Validación cruzada:** conteos y totales idénticos a los de Power BI (793 clientes, 1.862
  productos, 9.994 líneas, $2.297.200,86 de ventas y $286.397,02 de ganancia).

La consulta de ventas de los últimos 30 días está en
[`consulta_ultimos_30_dias.sql`](consulta_ultimos_30_dias.sql). Usa `DATEADD` sobre
`MAX(fecha_compra)` en lugar de una fecha fija, así sigue siendo válida si entran datos nuevos.

### 5. Medidas DAX

```dax
Ventas Totales = SUM(ventas[total_venta])
Ganancia Total = SUM(ventas[ganancia])
Margen % = DIVIDE([Ganancia Total], [Ventas Totales])
Operaciones = COUNTROWS(ventas)
Operaciones con Pérdida = CALCULATE([Operaciones], ventas[ganancia] < 0)
Pérdida por Sobredescuento = CALCULATE([Ganancia Total], ventas[descuento] > 0.20)
```

`Margen %` es una medida y no una columna calculada: como columna, el visual sumaba los márgenes
fila por fila (1.202,42) en lugar de calcular el margen del total. Antes de armar los visuales,
validé cada medida contra un valor calculado por separado.

### 6. Dashboard

Una página pensada para un equipo comercial no técnico: cuatro KPIs, cuatro visuales con títulos
que enuncian la conclusión y segmentadores por región, categoría y año.

---

## Limitaciones

- El dataset no tiene costos desagregados: no se puede separar el efecto del descuento del de los
  costos o el flete.
- No distingue descuentos estratégicos (captación, liquidación) de descuentos sin control.
- El análisis es descriptivo y correlacional: muestra que los descuentos altos pierden dinero,
  pero no aísla el descuento como única causa.
- Los datos llegan hasta 2017.

---

## Estructura del repositorio

| Ruta | Contenido |
|---|---|
| [`retailpro_descuentos.pbix`](retailpro_descuentos.pbix) | Modelo y dashboard en Power BI |
| [`consulta_ultimos_30_dias.sql`](consulta_ultimos_30_dias.sql) | Consulta SQL de la entrega final |
| [`RetailPro_Informe_Final.pdf`](RetailPro_Informe_Final.pdf) | Informe completo del proyecto |
| `dashboard.png`, `modelo_estrella.png`, `power_query.png` | Capturas del dashboard, el modelo y Power Query |
| `modulo2/`, `modulo3/` | Checkpoints previos de la cursada |

### Checkpoints previos

Antes de la entrega final, trabajé sobre un modelo distinto con datos sintéticos. En el módulo 2
practiqué tipos de datos y DDL; en el módulo 3 diseñé y cargué un modelo de cinco tablas en 3NF,
con PK, FK y restricciones nombradas. La documentación está en
[`modulo3/README.md`](modulo3/README.md).
