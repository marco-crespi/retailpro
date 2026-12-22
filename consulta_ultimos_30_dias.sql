-- =====================================================
-- RetailPro · Consulta de ventas de los ultimos 30 dias
-- Autor: Marco Crespi · Carrera Data Analytics · Coderhouse
-- Motor: Microsoft SQL Server Express (T-SQL)
-- =====================================================
-- Consigna: nombre del cliente, fecha de compra y total de la
-- venta de los ultimos 30 dias, ordenado por fecha descendente.
--
-- El filtro no usa una fecha fija: calcula los ultimos 30 dias
-- respecto de la ultima venta registrada (MAX(fecha_compra)),
-- asi la consulta sigue siendo valida si se cargan datos nuevos.
--
-- Resultado sobre el dataset completo: 477 registros
-- (30/11/2017 al 30/12/2017).
-- =====================================================

SELECT
    c.nombre_cliente,
    v.fecha_compra,
    v.total_venta
FROM ventas v
INNER JOIN clientes c
    ON v.id_cliente = c.id_cliente
WHERE v.fecha_compra >= DATEADD(DAY, -30,
        (SELECT MAX(fecha_compra) FROM ventas))
ORDER BY v.fecha_compra DESC;
