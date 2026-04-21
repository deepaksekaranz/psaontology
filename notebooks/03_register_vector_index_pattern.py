# Databricks notebook source
# MAGIC %md
# MAGIC # Layer 3b — Vector Search index pattern (Delta Sync)
# MAGIC
# MAGIC **Prerequisites:** Vector Search enabled; embedding model endpoint (e.g. `databricks-gte-large-en`).

# COMMAND ----------

# MAGIC %pip install -q databricks-sdk>=0.40.0

# COMMAND ----------

dbutils.widgets.text("catalog", "main")
dbutils.widgets.text("vs_endpoint", "psa-ontology-vs")
dbutils.widgets.text("embedding_model", "databricks-gte-large-en")

# COMMAND ----------

catalog = dbutils.widgets.get("catalog").strip()
vs_ep = dbutils.widgets.get("vs_endpoint").strip()
embed_name = dbutils.widgets.get("embedding_model").strip()

idx = f"{catalog}.psa_ontology.psa_ontology_chunk_idx"
src = f"{catalog}.psa_ontology.ontology_pdf_chunk"

print(
    "\n".join(
        [
            "# databricks-sdk — uncomment after ontology_pdf_chunk exists",
            "from databricks.sdk import WorkspaceClient",
            "w = WorkspaceClient()",
            f"# create_endpoint: name={vs_ep!r}",
            f"# index name={idx!r}, source_table={src!r}, embed={embed_name!r}",
            "# See vector_search_indexes.create_index + delta_sync_index_spec in SDK docs.",
        ]
    )
)
