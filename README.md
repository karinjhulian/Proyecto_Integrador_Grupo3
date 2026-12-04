# 📊 Solución de BI para evaluar y optimizar la inversión en descuentos promocionales

**Proyecto Integrador · Grupo 3 · Licenciatura en Ingeniería de Ciencia de Datos e Inteligencia de Negocios · UNIVALLE**

![SQL Server](https://img.shields.io/badge/SQL%20Server-2014-CC2927?logo=microsoftsqlserver&logoColor=white)
![SSIS](https://img.shields.io/badge/ETL-SSIS-5C2D91?logo=visualstudio&logoColor=white)
![R](https://img.shields.io/badge/R-R%20Markdown-276DC3?logo=r&logoColor=white)
![Python](https://img.shields.io/badge/Python-PuLP-3776AB?logo=python&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Tablero-F2C811?logo=powerbi&logoColor=black)
![Estado](https://img.shields.io/badge/avance-Fases%201%20a%206%20(completo)-8E0E46)

> ¿Las campañas promocionales de un e-commerce generan suficientes ventas para compensar el ingreso que se cede en descuentos? Este proyecto lo responde con un **data warehouse**, **análisis estadístico y econométrico**, **evaluación financiera y de marketing**, un **modelo de optimización** y un **tablero de Power BI**, sobre las ventas de 2016 a 2022. Todos los montos están en USD.

---

## 👥 Equipo

| Integrante |
|---|
| Rocha Gonzales, Karin Jhulian |
| Torrez Raña, Sebastián |
| Lecoña Chavez, Camila Milagros |

**Docente:** Lic. Carol Osinaga

---

## 🎯 Objetivo y meta SMART

**Objetivo general:** desarrollar una solución de Business Intelligence basada en el data warehouse **MarketingDW** que determine si las campañas compensan el ingreso cedido en descuentos y que defina y monitoree la política promocional necesaria para alcanzar la meta.

**Meta SMART:** aumentar el ingreso neto anual de **105.9 a por lo menos 109.0 millones (≈ +3 %) en 12 meses**, reduciendo el descuento cedido de **4.2 % a como máximo 1.5 %** del ingreso bruto, sin que las unidades vendidas caigan más de 2 %.

---

## 🔎 Resultados principales

| Indicador | Resultado |
|---|---|
| Órdenes analizadas | 50,000 (274,566 líneas de venta) |
| Descuento cedido 2016–2022 | 32.8 millones (4.2 % del ingreso bruto) |
| Aumento de ventas necesario para compensar el descuento | **+17.5 %** |
| Aumento observado del ingreso bruto por orden con campaña | **−0.9 %** (*p* = .153, no significativo) |
| Clientes que dependen del descuento | 0 (ingreso en riesgo ≤ 1.48 %) |
| Política óptima (Fase 5) | **Descuento fijo de 5 %** en las 15 campañas y 20 categorías |
| Mejora del ingreso neto | **+3.12 millones al año** → 109.0 millones (meta cumplida) |
| Descuento cedido con la política | 1.42 % del ingreso bruto (meta ≤ 1.5 %) |

**Conclusión:** las campañas no aumentan las ventas lo suficiente para pagar su descuento. Un descuento fijo de 5 % es la única política que cumple la meta en todos los escenarios de riesgo, y el tablero de Power BI permite aplicarla y vigilarla por trimestre.

---

## 🧭 Fases del proyecto

| Fase | Materia | Qué se hizo |
|---|---|---|
| 1 | Proyecto Integrador | Problema, meta SMART, requerimientos, KPIs e hipótesis |
| 2 | Data Warehousing | DW en esquema estrella (MarketingDW) cargado con SSIS |
| 3 | Métodos Estadísticos IV · Modelización Empresarial I | Pruebas de hipótesis, regresión, supervivencia; modelo dinámico y polinomial |
| 4 | Dirección Financiera · Dirección de Marketing | Evaluación financiera de la política de descuentos; RFM, segmentación y oportunidades |
| 5 | Optimización Empresarial I | Programación lineal entera mixta (1,815 variables binarias) con PuLP y CBC |
| 6 | Proyecto Integrador | Tablero de Power BI de 12 páginas conectado al DW |
| + | Aporte adicional | **PromoSense**: aplicación web que aplica el mismo método a cualquier negocio |

---

## 🗂️ Estructura del repositorio

```
Proyecto_Integrador_Grupo3/
├── 02_Fase2_DataWarehouse/
│   ├── Proyecto_SSIS_VisualStudio.rar        → paquete ETL (SSIS)
│   └── Bases_SQLServer.rar                   → respaldos .bak de MarketingOLTP y MarketingDW
├── 03_Fase3/
│   ├── 3.1_Estadistica/                      → análisis estadístico (.Rmd + .html)
│   └── 3.2_Modelizacion/                     → modelos econométricos (.Rmd + .html)
├── 04_Fase4/
│   ├── 4.1_Direccion_Financiera/             → Fase4_Financiera_Grupo3.xlsx (fórmulas enlazadas)
│   └── 4.2_Direccion_Marketing/              → mercado, clientes y segmentación (.Rmd + .html)
├── 05_Fase5_Optimizacion/
│   ├── Proyecto_Integrador_Fase5_Optimizacion_DW.ipynb (+ .html)
│   └── Fase5_Optimizacion_Empresarial_Grupo3.docx
├── 06_Fase6_BI/
│   ├── Proyecto_Integrador_Fase_6.pbix       → tablero de Power BI
│   ├── Tablero_Proyecto_Integrador_Fase_6.pdf
│   └── Kit/                                  → vistas SQL, exportación de modelos, tema, medidas DAX y CSV
├── 07_Informes/
│   └── Informe_Proyecto_Integrador_Fases_1_a_6 (.docx y .pdf)
└── 08_PromoSense/
    └── promosense.zip                        → aplicación web (Streamlit)
```

---

## ▶️ Cómo reproducir

1. Restaurar `MarketingOLTP.bak` y `MarketingDW.bak` en SQL Server (2014 o superior).
2. Fases 3 y 4: abrir los `.Rmd` en RStudio, cambiar el nombre del servidor en el bloque de conexión y compilar.
3. Fase 5: ejecutar el notebook con Python 3 y `pulp`.
4. Fase 6: ejecutar `Kit/01_vistas_bi_MarketingDW.sql` sobre MarketingDW, copiar los CSV de `Kit/csv` a `C:\ProyectoIntegrador\BI`, abrir el `.pbix` y, en **Archivo → Opciones → Configuración regional**, elegir **Inglés (Estados Unidos)** antes de actualizar.
5. PromoSense: descomprimir y seguir su `README.md` (`py -m pip install -r requirements.txt` y `py -m streamlit run app.py`).

---

**Fuente de datos:** sharangkulkarni. (s. f.). *OLTP: Ecommerce data* [Conjunto de datos]. Kaggle. https://www.kaggle.com/datasets/sharangkulkarni/oltp-ecommerce-data
