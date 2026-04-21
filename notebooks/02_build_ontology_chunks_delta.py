# Databricks notebook source
# MAGIC %md
# MAGIC # Layer 3a — Ontology + document chunks in Delta (LLM / Vector Search input)
# MAGIC
# MAGIC Creates **psa_ontology.ontology_pdf_chunk** with text segments. In production, replace inserts with **Autoloader** + **ai_extract** on Volume files.
# MAGIC Optional: add columns via `ai_query` / `ai_extract` when AI Functions are enabled.

# COMMAND ----------

dbutils.widgets.text("catalog", "main")

# COMMAND ----------

from pyspark.sql import functions as F

catalog = dbutils.widgets.get("catalog").strip()

spark.sql(
    f"""
CREATE TABLE IF NOT EXISTS {catalog}.psa_ontology.ontology_pdf_chunk (
  chunk_id STRING NOT NULL,
  source_pdf STRING NOT NULL,
  domain STRING NOT NULL,
  chunk_text STRING NOT NULL,
  page_hint INT,
  ingested_at TIMESTAMP
) USING DELTA
COMMENT 'Chunked enterprise text aligned to PSA domains — feeds Vector Search and agents.'
"""
)

rows = [
    (
        "CHK-001",
        "01_enterprise_ontology_narrative.pdf",
        "ontology_narrative",
        "Domains: Operations, Assets, Finance, Sustainability. "
        "Entities include Vessel, PortCall, Berth, Terminal, Container, Crane. "
        "Relationships: PortCall made_by Vessel; mooring_at Berth; "
        "Container handled_during PortCall via call_id. "
        "Delayed berth: ATA more than 2 hours after berthing window start.",
        1,
    ),
    (
        "CHK-002",
        "02_berth_allocation_schedule.pdf",
        "psa_operations",
        "Berthing plan maps vessels to berth_code within terminal_code. "
        "Use fact_port_call for ETA, ATA, ETD, ATD and dim_berth for quay metadata.",
        1,
    ),
    (
        "CHK-003",
        "03_crane_productivity.pdf",
        "psa_operations",
        "fact_crane_operation stores lift_start_ts, lift_end_ts, crane_id, call_id, move_type. "
        "Join dim_crane for crane_type and reach_m.",
        1,
    ),
    (
        "CHK-004",
        "04_container_yard_inventory.pdf",
        "psa_operations",
        "container_id is synonym for box id and CNTR. "
        "fact_container_inventory links yard_block and inventory_status to call_id.",
        1,
    ),
    (
        "CHK-005",
        "05_emissions_shore_power.pdf",
        "psa_sustainability",
        "fact_emissions_snapshot holds co2e_metric_tonnes and shore_power_kwh per call_id "
        "for GHG KPIs.",
        1,
    ),
    (
        "CHK-006",
        "06_tariff_commercial_lines.pdf",
        "psa_finance",
        "fact_tariff_line lists charge_category e.g. BERTH_DUES, WHARFAGE in SGD per call_id.",
        1,
    ),
]

df = spark.createDataFrame(
    rows,
    ["chunk_id", "source_pdf", "domain", "chunk_text", "page_hint"],
).withColumn("ingested_at", F.current_timestamp())

df.createOrReplaceTempView("_chunks")

spark.sql(
    f"""
MERGE INTO {catalog}.psa_ontology.ontology_pdf_chunk t
USING _chunks s
ON t.chunk_id = s.chunk_id
WHEN MATCHED THEN UPDATE SET
  source_pdf = s.source_pdf,
  domain = s.domain,
  chunk_text = s.chunk_text,
  page_hint = s.page_hint,
  ingested_at = s.ingested_at
WHEN NOT MATCHED THEN INSERT *
"""
)

display(spark.sql(f"SELECT * FROM {catalog}.psa_ontology.ontology_pdf_chunk"))

# COMMAND ----------

# MAGIC %md
# MAGIC ### Optional — AI extract enrichment (uncomment when `ai_extract` available)
# MAGIC ```sql
# MAGIC -- ALTER TABLE catalog.psa_ontology.ontology_pdf_chunk ADD COLUMN ai_entities STRING;
# MAGIC -- UPDATE catalog.psa_ontology.ontology_pdf_chunk SET ai_entities =
# MAGIC --   ai_extract(chunk_text, 'Return JSON with entity names and domain tags');
# MAGIC ```
