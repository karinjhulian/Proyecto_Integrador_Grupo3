<div align="center">

<img src="assets/univalle.png" alt="Logo de la Universidad Privada del Valle" width="110">

# Business Intelligence para optimizar la inversión en descuentos promocionales

**¿Las campañas de un e-commerce venden lo suficiente para pagar su descuento?**<br>
Un proyecto de punta a punta: del dato transaccional a la decisión de negocio.

![SQL Server](https://img.shields.io/badge/SQL%20Server-2014-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![SSIS](https://img.shields.io/badge/ETL-SSIS-5C2D91?style=for-the-badge&logo=visualstudio&logoColor=white)
![R](https://img.shields.io/badge/R-Markdown-276DC3?style=for-the-badge&logo=r&logoColor=white)
![Python](https://img.shields.io/badge/Python-PuLP-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Tablero-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Streamlit](https://img.shields.io/badge/Streamlit-PromoSense-FF4B4B?style=for-the-badge&logo=streamlit&logoColor=white)

![Estado](https://img.shields.io/badge/estado-completo%20·%20Fases%201%20a%206-8E0E46?style=flat-square)
![Periodo](https://img.shields.io/badge/datos-2016–2022-4A3F45?style=flat-square)
![Moneda](https://img.shields.io/badge/montos-USD-4A3F45?style=flat-square)

[**📄 Informe final**](07_Informes/Informe_Proyecto_Integrador_Fases_1_a_6.pdf) · [**📊 Tablero (PDF)**](06_Fase6_BI/Tablero_Proyecto_Integrador_Fase_6.pdf) · [**🚀 PromoSense**](08_PromoSense/)

</div>

---

## 📌 Contenido

- [El problema](#-el-problema)
- [Objetivo y meta SMART](#-objetivo-y-meta-smart)
- [Resultados en cifras](#-resultados-en-cifras)
- [Arquitectura de la solución](#-arquitectura-de-la-solución)
- [Fases del proyecto](#-fases-del-proyecto)
- [Tablero de Power BI](#-tablero-de-power-bi)
- [PromoSense](#-promosense-aporte-adicional)
- [Estructura del repositorio](#-estructura-del-repositorio)
- [Cómo reproducir](#-cómo-reproducir)
- [Equipo](#-equipo)

---

## 🧩 El problema

Una tienda en línea de Estados Unidos (500 clientes, 50,000 órdenes, 20 categorías) vende casi lo mismo cada año, unos **107 millones de USD**, y aun así realiza **15 campañas anuales** con descuentos de 5 % a 25 %. En siete años cedió **32.8 millones de USD** en descuentos.

> **Pregunta del proyecto:** ¿generan las campañas un aumento de ventas suficiente para compensar el ingreso que se cede en descuentos y, si no, cómo debería asignarse esa inversión para maximizar el ingreso neto?

---

## 🎯 Objetivo y meta SMART

**Objetivo general:** desarrollar una solución de Business Intelligence basada en el data warehouse **MarketingDW** que determine si las campañas compensan el ingreso cedido en descuentos y que defina y monitoree la política promocional necesaria para alcanzar la meta.

| Indicador | Línea base (2022) | Meta en 12 meses |
|:--|:--:|:--:|
| Ingreso neto anual | 105.9 M USD | **≥ 109.0 M USD** (≈ +3 %) |
| Descuento cedido / ingreso bruto | 4.2 % | **≤ 1.5 %** |
| Unidades vendidas | — | sin caer más de 2 % |

---

## 📈 Resultados en cifras

<table>
<tr>
<td align="center" width="25%"><h2>+17.5 %</h2>aumento de ventas <b>necesario</b> para pagar el descuento</td>
<td align="center" width="25%"><h2>−0.9 %</h2>aumento <b>observado</b><br>(<i>p</i> = .153)</td>
<td align="center" width="25%"><h2>+3.12 M</h2>USD de ingreso neto al año con un descuento fijo de 5 %</td>
<td align="center" width="25%"><h2>1.42 %</h2>descuento cedido con la nueva política</td>
</tr>
</table>

- ❌ **La hipótesis no se sostiene:** las campañas no aumentan el ingreso bruto, las unidades, las órdenes ni la recompra.
- 👥 **Ningún cliente depende del descuento:** el ingreso en riesgo al reducirlo es como máximo 1.48 %.
- ✅ **Decisión:** un descuento fijo de 5 % en las 15 campañas y 20 categorías es la única política que cumple la meta en todos los escenarios de riesgo, y el modelo de optimización lo confirma.
- 🎯 **Meta cumplida:** el ingreso neto pasa de 105.9 a **109.0 M USD** y el descuento cedido baja a **1.42 %**.

---

## 🧱 Arquitectura de la solución

```mermaid
flowchart LR
    A[("OLTP: Ecommerce data<br/>12 tablas · Kaggle")] -->|ETL en SSIS| B[("MarketingDW<br/>esquema estrella")]
    B --> C["R Markdown<br/>estadística · modelización · marketing"]
    B --> D["Excel<br/>evaluación financiera"]
    B --> E["Python + PuLP<br/>optimización"]
    B --> F["Power BI<br/>tablero de 12 páginas"]
    C --> F
    E --> F
    style B fill:#8E0E46,color:#ffffff,stroke:#8E0E46
    style F fill:#F2C811,color:#000000,stroke:#F2C811
```

---

## 🧭 Fases del proyecto

| Fase | Materia | Qué responde | Archivos |
|:--:|:--|:--|:--|
| **1** | Proyecto Integrador | Problema, meta SMART, KPIs e hipótesis | [Informe](07_Informes/) |
| **2** | Data Warehousing | Data warehouse en estrella cargado con SSIS (274,566 líneas) | [02_Fase2](02_Fase2_DataWarehouse/) |
| **3** | Métodos Estadísticos IV | ¿Las campañas venden más? Pruebas, regresión y supervivencia | [3.1](03_Fase3/3.1_Estadistica/) |
| **3** | Modelización Empresarial I | ¿Qué escenario alcanza la meta? Modelo dinámico y polinomial | [3.2](03_Fase3/3.2_Modelizacion/) |
| **4** | Dirección Financiera | ¿Cuánto cuesta la política y qué alternativa conviene? | [4.1](04_Fase4/4.1_Direccion_Financiera/) |
| **4** | Dirección de Marketing | ¿Algún cliente depende del descuento? RFM y segmentación | [4.2](04_Fase4/4.2_Direccion_Marketing/) |
| **5** | Optimización Empresarial I | ¿Cuánto descontar en cada categoría y campaña? (1,815 variables binarias) | [05_Fase5](05_Fase5_Optimizacion/) |
| **6** | Proyecto Integrador | ¿Cómo aplicar y vigilar la decisión? Tablero de Power BI | [06_Fase6](06_Fase6_BI/) |

---

## 📊 Tablero de Power BI

<div align="center">
<img src="assets/tablero_resumen.png" alt="Página Resumen ejecutivo del tablero de Power BI" width="900">
<br><sub>Resumen ejecutivo: ingreso neto proyectado frente a la meta, descuento cedido y recomendaciones.</sub>
</div>

El tablero tiene **12 páginas**: siete describen el negocio (ventas, clientes, productos, proveedores, campañas, métodos de pago y descuentos) y cinco presentan la decisión (resumen, escenarios, impacto financiero, segmentos y seguimiento trimestral de la meta).

---

## 🚀 PromoSense (aporte adicional)

<div align="center">
<img src="assets/promosense_inicio.png" alt="Pantalla de inicio de la aplicación PromoSense" width="820">
</div>

Durante el proyecto surgió una idea: el método no depende de esta empresa. **PromoSense** es una aplicación web en Streamlit donde cualquier negocio sube sus ventas en un CSV y responde cuatro preguntas:

| | Pregunta | Método |
|:--:|:--|:--|
| 1 | ¿Mis campañas funcionan? | Ventas de cada campaña frente a sus días vecinos |
| 2 | ¿Quiénes son mis clientes? | Segmentación RFM e ingreso en riesgo |
| 3 | ¿Cuánto debo descontar? | Programación lineal entera binaria (PuLP + CBC) |
| 4 | ¿Cómo lo compruebo? | Tamaño de muestra de una prueba controlada |

Con los datos del proyecto, la aplicación reproduce todas las cifras del informe.

---

## 📁 Estructura del repositorio

<details>
<summary><b>Ver la estructura completa</b></summary>

```
Proyecto_Integrador_Grupo3/
├── 02_Fase2_DataWarehouse/
│   ├── Proyecto_SSIS_VisualStudio.rar        → paquete ETL (SSIS)
│   └── Bases_SQLServer.rar                   → respaldos .bak de MarketingOLTP y MarketingDW
├── 03_Fase3/
│   ├── 3.1_Estadistica/                      → análisis estadístico (.Rmd + .html)
│   └── 3.2_Modelizacion/                     → modelos econométricos (.Rmd + .html)
├── 04_Fase4/
│   ├── 4.1_Direccion_Financiera/             → Fase4_Financiera_Grupo3.xlsx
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
├── 08_PromoSense/
│   └── promosense.zip                        → aplicación web (Streamlit)
└── assets/                                   → imágenes de este README
```

</details>

---

## 🔧 Cómo reproducir

<details>
<summary><b>Ver los pasos</b></summary>

1. **Bases de datos:** restaurar `MarketingOLTP.bak` y `MarketingDW.bak` en SQL Server (2014 o superior).
2. **Fases 3 y 4:** abrir los `.Rmd` en RStudio, cambiar el nombre del servidor en el bloque de conexión y compilar.
3. **Fase 5:** ejecutar el notebook con Python 3 y la librería `pulp`.
4. **Fase 6:**
   - Ejecutar `Kit/01_vistas_bi_MarketingDW.sql` sobre MarketingDW.
   - Copiar los CSV de `Kit/csv` a `C:\ProyectoIntegrador\BI`.
   - Abrir el `.pbix` y, en **Archivo → Opciones → Configuración regional**, elegir **Inglés (Estados Unidos)** antes de actualizar.
5. **PromoSense:** descomprimir y ejecutar:
   ```bash
   py -m pip install -r requirements.txt
   py -m streamlit run app.py
   ```

</details>

---

## 👥 Equipo

<div align="center">

| Rocha Gonzales, Karin Jhulian | Torrez Raña, Sebastián | Lecoña Chavez, Camila Milagros |
|:--:|:--:|:--:|

**Docente:** Lic. Carol Osinaga<br>
Licenciatura en Ingeniería de Ciencia de Datos e Inteligencia de Negocios · **Universidad Privada del Valle (UNIVALLE)** · 2026

</div>

---

<sub>**Fuente de datos:** sharangkulkarni. (s. f.). *OLTP: Ecommerce data* [Conjunto de datos]. Kaggle. https://www.kaggle.com/datasets/sharangkulkarni/oltp-ecommerce-data</sub>
