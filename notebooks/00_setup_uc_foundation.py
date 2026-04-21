# Databricks notebook source
# MAGIC %md
# MAGIC # PSA Enterprise Ontology — Layer 1 & 2 (UC schemas, tables, FK/RELY, semantics, metrics)
# MAGIC
# MAGIC Runs ordered SQL from `sql/` (schemas → tables → constraints → comments → seed → metric view → volume).
# MAGIC **Widget `catalog`** must be writable. If **constraint** statements fail (privilege / syntax), run Layer-1 FK as optional — comments still help Genie.

# COMMAND ----------

dbutils.widgets.text("catalog", "main")

# COMMAND ----------

import re
from pathlib import Path

catalog = dbutils.widgets.get("catalog").strip()

# Resolve repo: same folder convention as pac_rag / mule demos
raw = dbutils.notebook.entry_point.getDbutils().notebook().getContext().notebookPath().get()
orch = raw if raw.startswith("/Workspace") else "/Workspace" + raw
if "/notebooks/" not in orch:
    raise RuntimeError("Run from repo `notebooks/00_setup_uc_foundation.py`")
REPO_ROOT_WS = orch.rsplit("/notebooks/", 1)[0]
ROOT = (
    REPO_ROOT_WS.replace("/Workspace", "/dbfs/Workspace", 1)
    if not REPO_ROOT_WS.startswith("/dbfs")
    else REPO_ROOT_WS
)
sql_dir = Path(ROOT) / "sql"
if not sql_dir.is_dir():
    sql_dir = Path("/dbfs/FileStore/psa_enterprise_ontology_demo/sql")  # fallback

order = [
    "00_create_schemas.sql",
    "01_create_tables_core.sql",
    "02_constraints_rely.sql",
    "03_comments_semantics.sql",
    "04_seed_data.sql",
    "05_metric_view.sql",
    "06_create_volume.sql",
]

def sub_catalog(sql_text: str) -> str:
    return sql_text.replace("${CATALOG}", catalog)

for name in order:
    path = sql_dir / name
    if not path.is_file():
        print(f"SKIP missing {path}")
        continue
    text = sub_catalog(path.read_text())
    print(f"--- {name} ---")
    for stmt in re.split(r";\s*\n", text):
        stmt = stmt.strip()
        if not stmt or stmt.startswith("--"):
            continue
        try:
            spark.sql(stmt)
        except Exception as e:
            print(f"STATEMENT ERROR (continuing): {e}\n---\n{stmt[:400]}...\n---")
    print(f"OK {name}")

print(f"Finished UC foundation in catalog `{catalog}`.")

# COMMAND ----------

# MAGIC %md
# MAGIC ### Smoke query
# MAGIC Run in SQL warehouse or next cell:

# COMMAND ----------

display(
    spark.sql(
        f"""
    SELECT * FROM {catalog}.psa_operations.fact_port_call
    ORDER BY call_id
  """
    )
)
