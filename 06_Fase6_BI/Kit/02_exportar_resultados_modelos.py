"""
Proyecto Integrador - Fase 6
Exporta a CSV los resultados de los modelos que usa el tablero de Power BI:
  - bi_efecto_campanas.csv      aumento observado de cada campaña frente al necesario (Fase 4, Marketing)
  - bi_asignacion_optima.csv    descuento óptimo por categoría y campaña (Fase 5)
  - bi_sensibilidad_lambda.csv  ingreso neto de cada política según lambda (Fases 3 y 5)
Uso:  pip install "pulp==2.9.0" pyodbc pandas scipy
      python 02_exportar_resultados_modelos.py
"""
import pandas as pd
import pulp
import pyodbc
from scipy import stats

SERVIDOR = "T003-Fila2-12"
CARPETA = "."

drivers = [d for d in ["ODBC Driver 17 for SQL Server", "SQL Server Native Client 11.0",
                       "ODBC Driver 13 for SQL Server", "SQL Server"] if d in pyodbc.drivers()]


def conectar(base):
    return pyodbc.connect(f"DRIVER={{{drivers[0]}}};SERVER={SERVIDOR};DATABASE={base};Trusted_Connection=yes;")


con_dw = conectar("MarketingDW")
con_oltp = conectar("MarketingOLTP")


def renombrar(df):
    return df.rename(columns={c: "campana_key" for c in df.columns if c.lower().startswith("campa") and c.lower().endswith("_key")})


fact = renombrar(pd.read_sql("SELECT * FROM FACT_VENTAS", con_dw))
productos = pd.read_sql("SELECT producto_key, category_name FROM DIM_PRODUCTO", con_dw)
tabla_camp = pd.read_sql("SELECT name FROM sys.tables WHERE name LIKE 'DIM[_]CAMP%'", con_dw)["name"][0]
campanas = renombrar(pd.read_sql(f"SELECT * FROM [{tabla_camp}]", con_dw))
orders = pd.read_sql("SELECT order_id, order_date FROM orders", con_oltp)
orders["order_date"] = pd.to_datetime(orders["order_date"])
orders["anio"] = orders["order_date"].dt.year

lineas = fact.merge(productos, on="producto_key").merge(orders, on="order_id")
anios = lineas["anio"].nunique()
neto_2022 = lineas.loc[lineas["anio"] == 2022, "monto_venta"].sum()

# ---------- 1. Efecto de cada campaña frente a sus días vecinos ----------
ordenes = lineas.groupby("order_id").agg(fecha=("order_date", "first"), campana_key=("campana_key", "first"),
                                         bruto=("subtotal", "sum"), neto=("monto_venta", "sum")).reset_index()
ordenes["anio"] = ordenes["fecha"].dt.year
diario = ordenes.groupby("fecha")["bruto"].sum()
diario = diario.reindex(pd.date_range(diario.index.min(), diario.index.max()), fill_value=0)
dias_campana = set(ordenes.loc[ordenes["campana_key"] != -1, "fecha"])

# Cada ejecución de una campaña son días consecutivos (así ChristmasSale del 26/12 al 01/01 cuenta como una sola)
ep = ordenes.loc[ordenes["campana_key"] != -1, ["campana_key", "fecha"]].drop_duplicates().sort_values(["campana_key", "fecha"])
ep["episodio"] = (ep.groupby("campana_key")["fecha"].diff().dt.days.fillna(99) > 3).cumsum()
ep = ep.groupby(["campana_key", "episodio"])["fecha"].agg(ini="min", fin="max").reset_index()

filas = []
for camp, _, ini, fin in ep.itertuples(index=False):
    anio = ini.year
    vecinos = [d for d in pd.date_range(ini - pd.Timedelta(days=21), fin + pd.Timedelta(days=21))
               if (d < ini or d > fin) and d not in dias_campana and d in diario.index]
    filas.append({"campana_key": camp, "anio": anio,
                  "aumento": diario[ini:fin].mean() / diario[vecinos].mean() - 1})
efecto = pd.DataFrame(filas)
resumen = efecto.groupby("campana_key")["aumento"].agg(["mean", "std", "count"]).reset_index()
resumen["limite_superior"] = resumen["mean"] + stats.t.ppf(0.975, resumen["count"] - 1) * resumen["std"] / resumen["count"] ** 0.5
desc = ordenes[ordenes["campana_key"] != -1].groupby("campana_key").agg(bruto=("bruto", "sum"), neto=("neto", "sum")).reset_index()
desc["descuento"] = 1 - desc["neto"] / desc["bruto"]
resumen = resumen.merge(desc[["campana_key", "descuento"]]).merge(campanas[["campana_key", "campaign_name", "offer_week"]])
resumen["aumento_necesario"] = resumen["descuento"] / (1 - resumen["descuento"])
resumen = resumen.rename(columns={"campaign_name": "campana", "offer_week": "semana", "mean": "aumento_observado"})
resumen["semana"] = resumen["semana"].astype(int)
resumen["cubre_descuento"] = (resumen["limite_superior"] >= resumen["aumento_necesario"]).map({True: "Sí", False: "No"})
resumen[["campana", "semana", "descuento", "aumento_observado", "limite_superior", "aumento_necesario", "cubre_descuento"]] \
    .to_csv(f"{CARPETA}/bi_efecto_campanas.csv", index=False, encoding="utf-8-sig")

# ---------- 2. Modelo de optimización (Fase 5) ----------
celdas = (lineas[lineas["campana_key"] != -1].groupby(["category_name", "campana_key"], as_index=False)
          .agg(V=("subtotal", "sum"), N=("monto_venta", "sum")))
celdas[["V", "N"]] = celdas[["V", "N"]] / anios
celdas = celdas.merge(campanas[["campana_key", "campaign_name"]])
niveles = [0, 5, 10, 15, 20, 25]
P = (celdas["V"] - celdas["N"]).sum()
D_MAX = 0.015 * lineas.loc[lineas["anio"] == 2022, "subtotal"].sum()
E1 = celdas["N"].sum()


def resolver(lam):
    f = list(celdas.itertuples(index=False))
    camps = sorted(celdas["campana_key"].unique())
    m = pulp.LpProblem("Asignacion", pulp.LpMaximize)
    x = {(r, k): pulp.LpVariable(f"x_{r}_{k}", cat="Binary") for r in range(len(f)) for k in niveles}
    y = {i: pulp.LpVariable(f"y_{i}", cat="Binary") for i in camps}
    m += pulp.lpSum((f[r].V * (1 - lam) if k == 0 else f[r].V * (1 - k / 100)) * x[r, k] for (r, k) in x)
    for r in range(len(f)):
        m += pulp.lpSum(x[r, k] for k in niveles) == 1
    gasto = pulp.lpSum(f[r].V * k / 100 * x[r, k] for (r, k) in x if k > 0)
    m += gasto <= P
    m += gasto <= D_MAX
    for i in camps:
        activas = pulp.lpSum(x[r, k] for r in range(len(f)) if f[r].campana_key == i for k in niveles if k > 0)
        m += activas <= 20 * y[i]
        m += activas >= 5 * y[i]
    m += pulp.lpSum(y.values()) >= 8
    m.solve(pulp.PULP_CBC_CMD(msg=False))
    nivel = [max(niveles, key=lambda k: x[r, k].value()) for r in range(len(f))]
    return pulp.value(m.objective), nivel


Z, nivel = resolver(0.075)
asig = celdas.rename(columns={"category_name": "categoria", "campaign_name": "campana", "V": "ingreso_bruto", "N": "ingreso_neto_actual"})
asig["descuento_actual"] = 1 - asig["ingreso_neto_actual"] / asig["ingreso_bruto"]
asig["descuento_optimo"] = [n / 100 for n in nivel]
asig["descuento_cedido_actual"] = asig["ingreso_bruto"] - asig["ingreso_neto_actual"]
asig["descuento_cedido_optimo"] = asig["ingreso_bruto"] * asig["descuento_optimo"]
asig.drop(columns="campana_key").to_csv(f"{CARPETA}/bi_asignacion_optima.csv", index=False, encoding="utf-8-sig")

# ---------- 3. Sensibilidad a lambda ----------
sens = []
for l in [i / 100 for i in range(0, 16)]:
    z, _ = resolver(l)
    sens += [{"lambda": l, "politica": "Situación actual", "ingreso_neto_anual": neto_2022},
             {"lambda": l, "politica": "Eliminar todos los descuentos", "ingreso_neto_anual": neto_2022 + celdas["V"].sum() * (1 - l) - E1},
             {"lambda": l, "politica": "Optimización (modelo de la Fase 5)", "ingreso_neto_anual": neto_2022 + z - E1}]
pd.DataFrame(sens).to_csv(f"{CARPETA}/bi_sensibilidad_lambda.csv", index=False, encoding="utf-8-sig")

print("Listo. Ingreso neto anual con la política óptima:", round(neto_2022 + Z - E1))
