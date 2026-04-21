# Databricks notebook source
# MAGIC %md
# MAGIC # Upload ontology PDFs to Unity Catalog Volume
# MAGIC
# MAGIC Expects generated PDFs under `data/pdf_out` in this repo (run `python data/generate_psa_pdfs.py` locally, commit PDFs, or run generator on a cluster with ReportLab).
# MAGIC Copies to `/Volumes/<catalog>.psa_ontology.psa_docs/enterprise_pdf/`.

# COMMAND ----------

dbutils.widgets.text("catalog", "main")

# COMMAND ----------

catalog = dbutils.widgets.get("catalog").strip()
vol = f"/Volumes/{catalog}/psa_ontology/psa_docs"
dest = f"{vol}/enterprise_pdf"

raw = dbutils.notebook.entry_point.getDbutils().notebook().getContext().notebookPath().get()
if "/notebooks/" not in raw:
    raise RuntimeError("Run from notebooks/")
REPO_ROOT_WS = raw.split("/notebooks/")[0]
REPO_DRIVER = (
    REPO_ROOT_WS.replace("/Workspace", "/dbfs/Workspace", 1)
    if REPO_ROOT_WS.startswith("/Workspace")
    else REPO_ROOT_WS
)

src_dir = f"{REPO_DRIVER}/data/pdf_out"

dbutils.fs.mkdirs(dest)

try:
    listing = dbutils.fs.ls(src_dir)
except Exception as e:
    raise RuntimeError(
        f"No PDFs at {src_dir}. Generate with `python data/generate_psa_pdfs.py` and sync repo, or set path."
    ) from e

for name in listing:
    if name.name.endswith(".pdf"):
        src = name.path
        dst = f"{dest}/{name.name}"
        dbutils.fs.cp(src, dst, True)
        print(f"Copied {name.name} -> {dst}")

print("Volume paths (for Vector Search source URIs):", dest)
