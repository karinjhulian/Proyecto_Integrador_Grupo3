/* =====================================================================
   Proyecto Integrador - Fase 6: vistas para el tablero de Power BI
   Base: MarketingDW (lee también MarketingOLTP en el mismo servidor)
   Versión para SQL Server 2014 (compatible desde 2012 en adelante).
   Crea el esquema [bi] con 7 vistas. No modifica ninguna tabla del DW.
   Para borrar todo: ejecutar el bloque final (comentado).
   ===================================================================== */
USE MarketingDW;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'bi')
    EXEC('CREATE SCHEMA bi');
GO

/* 1. Ventas a nivel de línea, con la fecha exacta de la orden ---------- */
IF OBJECT_ID(N'bi.vw_ventas', N'V') IS NOT NULL DROP VIEW bi.vw_ventas;
GO
CREATE VIEW bi.vw_ventas AS
SELECT
    f.venta_key,
    f.order_id,
    CAST(o.order_date AS DATE)                    AS fecha,
    f.cliente_key,
    f.producto_key,
    f.proveedor_key,
    f.[campaña_key]                               AS campana_key,
    f.metodo_pago_key,
    f.quantity                                    AS unidades,
    f.subtotal                                    AS ingreso_bruto,
    f.monto_venta                                 AS ingreso_neto,
    f.subtotal - f.monto_venta                    AS descuento_cedido,
    f.discount                                    AS tasa_descuento,
    CASE WHEN f.[campaña_key] = -1 THEN N'Sin campaña' ELSE N'Con campaña' END AS tipo_venta
FROM dbo.FACT_VENTAS AS f
JOIN MarketingOLTP.dbo.orders AS o ON o.order_id = f.order_id;
GO

/* 2. Segmentación RFM y dependencia del descuento por cliente ----------- */
IF OBJECT_ID(N'bi.vw_clientes_rfm', N'V') IS NOT NULL DROP VIEW bi.vw_clientes_rfm;
GO
CREATE VIEW bi.vw_clientes_rfm AS
WITH ordenes AS (
    SELECT order_id, MIN(cliente_key) AS cliente_key, MIN(fecha) AS fecha,
           MAX(CASE WHEN campana_key <> -1 THEN 1 ELSE 0 END) AS con_campana,
           SUM(ingreso_neto) AS ingreso_neto
    FROM bi.vw_ventas
    GROUP BY order_id
),
clientes AS (
    SELECT cliente_key,
           COUNT(*)                                    AS ordenes,
           SUM(con_campana)                            AS ordenes_campana,
           SUM(ingreso_neto)                           AS ingreso_neto,
           DATEDIFF(DAY, MAX(fecha), '2022-12-31')     AS recencia_dias
    FROM ordenes
    GROUP BY cliente_key
),
puntajes AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recencia_dias DESC, cliente_key) AS R,
           NTILE(5) OVER (ORDER BY ordenes, cliente_key)            AS F,
           NTILE(5) OVER (ORDER BY ingreso_neto, cliente_key)       AS M
    FROM clientes
),
fm AS (
    SELECT *,
           CASE WHEN (F + M) % 2 = 0 THEN (F + M) / 2
                WHEN ((F + M) / 2) % 2 = 0 THEN (F + M) / 2
                ELSE (F + M) / 2 + 1 END AS FM          -- redondeo al par, igual que R
    FROM puntajes
)
SELECT fm.cliente_key,
       CONCAT(c.first_name, ' ', c.last_name, ' (#', fm.cliente_key, ')') AS cliente,  -- hay nombres repetidos
       c.country                                                         AS pais,
       ordenes, ordenes_campana,
       CAST(ordenes_campana AS FLOAT) / ordenes AS dependencia_descuento,
       ingreso_neto, recencia_dias, R, F, M, FM,
       CASE WHEN R >= 4 AND FM >= 4 THEN N'Campeones'
            WHEN R >= 3 AND FM >= 3 THEN N'Leales'
            WHEN R <= 2 AND FM >= 3 THEN N'En riesgo (alto valor)'
            WHEN R >= 4 THEN N'Recientes o potenciales'
            WHEN R = 3  THEN N'Necesitan atención'
            ELSE N'Hibernando' END AS segmento,
       CASE WHEN R >= 4 AND FM >= 4 THEN 1
            WHEN R >= 3 AND FM >= 3 THEN 2
            WHEN R <= 2 AND FM >= 3 THEN 3
            WHEN R >= 4 THEN 4
            WHEN R = 3  THEN 5
            ELSE 6 END AS orden_segmento
FROM fm
JOIN dbo.DIM_CLIENTE AS c ON c.cliente_key = fm.cliente_key;
GO

/* 3. Metas trimestrales de la meta SMART (base 2022) -------------------- */
/*    meta = ingreso neto 2022 del trimestre + mejora anual del escenario
      elegido (3,118,143) repartida según el descuento cedido del trimestre */
IF OBJECT_ID(N'bi.vw_metas_trimestrales', N'V') IS NOT NULL DROP VIEW bi.vw_metas_trimestrales;
GO
CREATE VIEW bi.vw_metas_trimestrales AS
WITH t AS (
    SELECT DATEPART(QUARTER, fecha) AS trimestre,
           SUM(ingreso_bruto)       AS ingreso_bruto_2022,
           SUM(ingreso_neto)        AS ingreso_neto_2022,
           SUM(descuento_cedido)    AS descuento_cedido_2022
    FROM bi.vw_ventas
    WHERE YEAR(fecha) = 2022
    GROUP BY DATEPART(QUARTER, fecha)
)
SELECT trimestre,
       CONCAT('T', trimestre)                                         AS etiqueta,
       ingreso_bruto_2022, ingreso_neto_2022, descuento_cedido_2022,
       descuento_cedido_2022 / SUM(descuento_cedido_2022) OVER ()     AS peso_descuento,
       ingreso_neto_2022 + 3118143 * descuento_cedido_2022 / SUM(descuento_cedido_2022) OVER () AS meta_ingreso_neto
FROM t;
GO

/* Relación entre el cliente del OLTP y el del DW (a través de la orden) */
IF OBJECT_ID(N'bi.vw_mapa_clientes', N'V') IS NOT NULL DROP VIEW bi.vw_mapa_clientes;
GO
CREATE VIEW bi.vw_mapa_clientes AS
SELECT DISTINCT o.customer_id, f.cliente_key
FROM MarketingOLTP.dbo.orders AS o
JOIN dbo.FACT_VENTAS AS f ON f.order_id = o.order_id;
GO

/* 4. Calificaciones de productos ---------------------------------------- */
IF OBJECT_ID(N'bi.vw_calificaciones', N'V') IS NOT NULL DROP VIEW bi.vw_calificaciones;
GO
CREATE VIEW bi.vw_calificaciones AS
SELECT m.cliente_key,
       c.category_name                   AS categoria,
       CAST(r.ratings AS DECIMAL(3, 1))  AS calificacion,
       CASE WHEN r.sentiment = 'good' THEN N'Positiva' ELSE N'Negativa' END AS sentimiento
FROM MarketingOLTP.dbo.customer_product_ratings AS r
JOIN bi.vw_mapa_clientes AS m ON m.customer_id = r.customer_id
JOIN MarketingOLTP.dbo.product AS p      ON p.product_id = r.product_id
JOIN MarketingOLTP.dbo.subcategory AS s  ON s.subcategory_id = p.subcategory_id
JOIN MarketingOLTP.dbo.category AS c     ON c.category_id = s.category_id;
GO

/* 5. Devoluciones ------------------------------------------------------- */
IF OBJECT_ID(N'bi.vw_devoluciones', N'V') IS NOT NULL DROP VIEW bi.vw_devoluciones;
GO
CREATE VIEW bi.vw_devoluciones AS
WITH ordenes AS (
    SELECT order_id, MIN(campana_key) AS campana_key FROM bi.vw_ventas GROUP BY order_id
)
SELECT d.order_id,
       CAST(d.return_date AS DATE)       AS fecha_devolucion,
       c.category_name                   AS categoria,
       d.reason                          AS motivo,
       CASE WHEN d.reason IN ('Defective product', 'Product damaged during shipping', 'Received wrong product',
                              'Item not as described', 'Product didn''t meet expectations') THEN N'Producto o envío'
            WHEN d.reason = 'Found a better deal' THEN N'Precio (mejor oferta)'
            ELSE N'Decisión del cliente' END AS tipo_motivo,
       CASE WHEN o.campana_key = -1 THEN N'Sin campaña' ELSE N'Con campaña' END AS tipo_venta,
       d.amount_refunded                 AS monto_reembolsado
FROM MarketingOLTP.dbo.returns AS d
JOIN ordenes AS o ON o.order_id = d.order_id
JOIN MarketingOLTP.dbo.product AS p      ON p.product_id = d.product_id
JOIN MarketingOLTP.dbo.subcategory AS s  ON s.subcategory_id = p.subcategory_id
JOIN MarketingOLTP.dbo.category AS c     ON c.category_id = s.category_id;
GO

/* 6. Métodos de pago con nombre en español --------------------------- */
IF OBJECT_ID(N'bi.vw_metodo_pago', N'V') IS NOT NULL DROP VIEW bi.vw_metodo_pago;
GO
CREATE VIEW bi.vw_metodo_pago AS
SELECT metodo_pago_key,
       CASE payment_method
            WHEN 'cash'        THEN N'Efectivo'
            WHEN 'debit card'  THEN N'Tarjeta de débito'
            WHEN 'credit card' THEN N'Tarjeta de crédito'
            WHEN 'upi'         THEN N'UPI (pago instantáneo)'
            WHEN 'net banking' THEN N'Banca por internet'
            ELSE payment_method END AS metodo_pago
FROM dbo.DIM_METODO_PAGO;
GO

/* Comprobación rápida: 274,566 líneas, 500 clientes, 4 trimestres, 5,000 calificaciones,
   2,500 devoluciones, 5 métodos de pago y 50 proveedores */
SELECT (SELECT COUNT(*) FROM bi.vw_ventas)             AS lineas,
       (SELECT COUNT(*) FROM bi.vw_clientes_rfm)       AS clientes,
       (SELECT COUNT(*) FROM bi.vw_metas_trimestrales) AS trimestres,
       (SELECT COUNT(*) FROM bi.vw_calificaciones)     AS calificaciones,
       (SELECT COUNT(*) FROM bi.vw_devoluciones)       AS devoluciones,
       (SELECT COUNT(*) FROM bi.vw_metodo_pago)        AS metodos_pago,
       (SELECT COUNT(DISTINCT proveedor_key) FROM bi.vw_ventas) AS proveedores;
GO

/* Para borrar las vistas y el esquema:
DROP VIEW bi.vw_metodo_pago, bi.vw_devoluciones, bi.vw_calificaciones, bi.vw_mapa_clientes,
          bi.vw_metas_trimestrales, bi.vw_clientes_rfm, bi.vw_ventas;
DROP SCHEMA bi;
*/
