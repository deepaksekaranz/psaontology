# Databricks notebook source
# MAGIC %md
# MAGIC # PSA Enterprise Ontology demo — orchestrator (Run all)
# MAGIC
# MAGIC Runs: **00** → **01** → **02** → **03**.

# COMMAND ----------

dbutils.widgets.text("catalog", "main")
dbutils.widgets.text("repo_workspace_override", "")

# COMMAND ----------

catalog = dbutils.widgets.get("catalog").strip()
override = dbutils.widgets.get("repo_workspace_override").strip()

raw = dbutils.notebook.entry_point.getDbutils().notebook().getContext().notebookPath().get()
if "/notebooks/" not in raw:
    raise RuntimeError("Notebook must live under notebooks/")
REPO_ROOT_WS = raw.rsplit("/notebooks/", 1)[0]
if override:
    REPO_ROOT_WS = override.rstrip("/")

base = f"{REPO_ROOT_WS}/notebooks"
widgets = {"catalog": catalog}
for nb in (
    "00_setup_uc_foundation.py",
    "01_upload_pdfs_to_volume.py",
    "02_build_ontology_chunks_delta.py",
    "03_register_vector_index_pattern.py",
):
    path = f"{base}/{nb}"
    dbutils.notebook.run(path, 3600, widgets)
    print(f"OK {path}")
