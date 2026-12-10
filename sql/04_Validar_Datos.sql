/* AventurX - Fase 1 - Validacion de datos sinteticos.
   Solo lectura de las tablas de negocio; no modifica ni elimina registros.
   Los resultados de las pruebas se guardan en una tabla temporal.
*/
USE AventurX;
GO
SET NOCOUNT ON;
DROP TABLE IF EXISTS #Validacion;
CREATE TABLE #Validacion (orden INT IDENTITY(1,1), prueba NVARCHAR(100), incidencias BIGINT);

INSERT #Validacion VALUES (N'16 tablas de usuario', ABS(16-(SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0)));
INSERT #Validacion VALUES (N'Claves foráneas deshabilitadas o no confiables', (SELECT COUNT(*) FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1));
INSERT #Validacion VALUES (N'Restricciones CHECK deshabilitadas o no confiables', (SELECT COUNT(*) FROM sys.check_constraints WHERE is_disabled=1 OR is_not_trusted=1));
INSERT #Validacion VALUES (N'30.000 ventas y 75.000 detalles', ABS(30000-(SELECT COUNT(*) FROM dbo.VENTA))+ABS(75000-(SELECT COUNT(*) FROM dbo.DETALLE_VENTA)));
INSERT #Validacion
SELECT N'Ventas sin detalle o con importes incorrectos',COUNT_BIG(*)
FROM dbo.VENTA v LEFT JOIN (SELECT id_venta,SUM(cantidad*precio_unitario) bruto,SUM(descuento) descuento,SUM(subtotal) neto FROM dbo.DETALLE_VENTA GROUP BY id_venta) d ON d.id_venta=v.id_venta
WHERE d.id_venta IS NULL OR v.subtotal<>d.bruto OR v.descuento<>d.descuento OR v.total<>d.neto+v.iva;
INSERT #Validacion
SELECT N'Compras sin detalle o con totales incorrectos',COUNT_BIG(*) FROM dbo.COMPRA c
LEFT JOIN (SELECT id_compra,SUM(subtotal) total FROM dbo.DETALLE_COMPRA GROUP BY id_compra) d ON c.id_compra=d.id_compra
WHERE d.id_compra IS NULL OR c.total<>d.total;
INSERT #Validacion
SELECT N'Fechas de venta, cliente o empleado incoherentes',COUNT_BIG(*) FROM dbo.VENTA v JOIN dbo.CLIENTE c ON c.id_cliente=v.id_cliente JOIN dbo.EMPLEADO e ON e.id_empleado=v.id_empleado
WHERE v.fecha_venta<c.fecha_registro OR v.fecha_venta<e.fecha_ingreso OR v.fecha_venta<'20230101' OR v.fecha_venta>='20261201';
INSERT #Validacion
SELECT N'Canal de venta distinto al de la sucursal',COUNT_BIG(*) FROM dbo.VENTA v JOIN dbo.SUCURSAL s ON s.id_sucursal=v.id_sucursal WHERE v.canal<>s.tipo;
INSERT #Validacion
SELECT N'IVA distinto a la tasa simulada',COUNT_BIG(*) FROM dbo.VENTA WHERE iva<>ROUND((subtotal-descuento)*CASE WHEN fecha_venta<'20240401' THEN 0.12 ELSE 0.15 END,2);
INSERT #Validacion
SELECT N'Existencias negativas', (SELECT COUNT_BIG(*) FROM dbo.INVENTARIO WHERE stock_actual<0 OR stock_minimo<0 OR stock_transito<0)+(SELECT COUNT_BIG(*) FROM dbo.HISTORIAL_INVENTARIO WHERE stock_actual<0 OR stock_minimo<0 OR stock_transito<0);
INSERT #Validacion
SELECT N'Combinaciones sucursal-producto sin inventario',COUNT_BIG(*) FROM dbo.SUCURSAL s CROSS JOIN dbo.PRODUCTO p LEFT JOIN dbo.INVENTARIO i ON i.id_sucursal=s.id_sucursal AND i.id_producto=p.id_producto WHERE i.id_producto IS NULL;
;WITH Meses AS (SELECT CONVERT(date,'20230131') fecha UNION ALL SELECT EOMONTH(fecha,1) FROM Meses WHERE fecha<'20261130')
INSERT #Validacion
SELECT N'Cortes mensuales faltantes o adicionales',COUNT_BIG(*)+(SELECT COUNT_BIG(*) FROM dbo.HISTORIAL_INVENTARIO WHERE fecha_corte<'20230131' OR fecha_corte>'20261130' OR fecha_corte<>EOMONTH(fecha_corte)) FROM Meses m CROSS JOIN dbo.INVENTARIO i LEFT JOIN dbo.HISTORIAL_INVENTARIO h ON h.fecha_corte=m.fecha AND h.id_sucursal=i.id_sucursal AND h.id_producto=i.id_producto WHERE h.fecha_corte IS NULL;
;WITH Entradas AS (SELECT EOMONTH(c.fecha_recepcion) fecha,c.id_sucursal,d.id_producto,SUM(d.cantidad) unidades FROM dbo.COMPRA c JOIN dbo.DETALLE_COMPRA d ON d.id_compra=c.id_compra WHERE c.estado=N'Recibida' GROUP BY EOMONTH(c.fecha_recepcion),c.id_sucursal,d.id_producto),
Salidas AS (SELECT EOMONTH(v.fecha_venta) fecha,v.id_sucursal,d.id_producto,SUM(d.cantidad) unidades FROM dbo.VENTA v JOIN dbo.DETALLE_VENTA d ON d.id_venta=v.id_venta WHERE v.estado=N'Completada' GROUP BY EOMONTH(v.fecha_venta),v.id_sucursal,d.id_producto),
Hist AS (SELECT *,LAG(stock_actual,1,0) OVER(PARTITION BY id_sucursal,id_producto ORDER BY fecha_corte) anterior FROM dbo.HISTORIAL_INVENTARIO)
INSERT #Validacion
SELECT N'Saldos históricos que no cuadran con movimientos',COUNT_BIG(*) FROM Hist h LEFT JOIN Entradas e ON e.fecha=h.fecha_corte AND e.id_sucursal=h.id_sucursal AND e.id_producto=h.id_producto LEFT JOIN Salidas s ON s.fecha=h.fecha_corte AND s.id_sucursal=h.id_sucursal AND s.id_producto=h.id_producto WHERE h.stock_actual<>h.anterior+ISNULL(e.unidades,0)-ISNULL(s.unidades,0);
;WITH Cortes AS (SELECT DISTINCT fecha_corte FROM dbo.HISTORIAL_INVENTARIO), Transito AS (SELECT h.fecha_corte,c.id_sucursal,d.id_producto,SUM(d.cantidad) unidades FROM Cortes h JOIN dbo.COMPRA c ON c.fecha_compra<=h.fecha_corte AND c.estado<>N'Anulada' AND (c.fecha_recepcion IS NULL OR c.fecha_recepcion>h.fecha_corte) JOIN dbo.DETALLE_COMPRA d ON d.id_compra=c.id_compra GROUP BY h.fecha_corte,c.id_sucursal,d.id_producto)
INSERT #Validacion
SELECT N'Stock histórico en tránsito incoherente',COUNT_BIG(*) FROM dbo.HISTORIAL_INVENTARIO h LEFT JOIN Transito t ON t.fecha_corte=h.fecha_corte AND t.id_sucursal=h.id_sucursal AND t.id_producto=h.id_producto WHERE h.stock_transito<>ISNULL(t.unidades,0);
INSERT #Validacion
SELECT N'Inventario actual distinto al último corte',COUNT_BIG(*) FROM dbo.INVENTARIO i LEFT JOIN dbo.HISTORIAL_INVENTARIO h ON h.id_sucursal=i.id_sucursal AND h.id_producto=i.id_producto AND h.fecha_corte='20261130' WHERE h.fecha_corte IS NULL OR i.stock_actual<>h.stock_actual OR i.stock_minimo<>h.stock_minimo OR i.stock_transito<>h.stock_transito;

-- Resultado 1: evidencia de las pruebas de calidad.
SELECT prueba AS Prueba,incidencias AS Incidencias,CASE WHEN incidencias=0 THEN N'CORRECTO' ELSE N'REVISAR' END AS Resultado FROM #Validacion ORDER BY orden;
-- Resultado 2: cobertura temporal, diversidad y volumen de ventas.
SELECT YEAR(v.fecha_venta) AS Anio,COUNT(*) AS VentasRegistradas,SUM(CASE WHEN v.estado=N'Completada' THEN 1 ELSE 0 END) AS Completadas,SUM(CASE WHEN v.estado=N'Anulada' THEN 1 ELSE 0 END) AS Anuladas,COUNT(DISTINCT v.id_cliente) AS ClientesDistintos,SUM(CASE WHEN v.estado=N'Completada' THEN v.total ELSE 0 END) AS FacturacionConIVA FROM dbo.VENTA v GROUP BY YEAR(v.fecha_venta) ORDER BY Anio;
-- Resultado 3: muestra del inventario disponible y pendiente por sucursal.
SELECT s.nombre AS Sucursal,SUM(i.stock_actual) AS StockFisico,SUM(i.stock_transito) AS StockEnTransito,SUM(CASE WHEN i.stock_actual<i.stock_minimo THEN 1 ELSE 0 END) AS ProductosBajoMinimo FROM dbo.INVENTARIO i JOIN dbo.SUCURSAL s ON s.id_sucursal=i.id_sucursal GROUP BY s.nombre ORDER BY s.nombre;
-- Resultado adicional: comprueba las restricciones existentes en las tablas.
-- Si no devuelve filas de infracciones, no se detectaron incumplimientos.
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS, ALL_ERRORMSGS;
DROP TABLE #Validacion;
GO
