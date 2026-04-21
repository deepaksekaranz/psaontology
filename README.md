# PSA Enterprise Ontology on Unity Catalog — Demo

**Story:** PSA Marine uses Databricks for its data platform and is comparing **Fabric IQ Ontology** (fixed, product-centric ontology) with a **Unity Catalog semantic layer** where **business meaning lives in UC** (constraints, column semantics, metric views, domain-scoped schemas) and an **LLM + vector index** continuously aligns **unstructured narrative** (PDFs, SOPs) with the governed relational model—so the ontology **evolves with the business** instead of being forced into a static graph SKU.

This repo is self-contained: **synthetic port data** (vessels, berths, cranes, schedules, containers), **PDFs** generated locally or in-workspace, **SQL** for schemas/tables/PK–FK (**RELY**), **business comments**, **metric views**, notebooks to **land PDFs on UC Volumes**, build an **ontology + document chunk Delta table**, sketch **Vector Search** indexing, and **agent instructions** for SQL–first grounded answers.

## Folder layout

| Path | Purpose |
|------|---------|
| `data/generate_psa_pdfs.py` | Builds all demo PDFs with ReportLab (no Databricks required). Output: `data/pdf_out/`. |
| `sql/` | Ordered scripts: schemas, DDL with constraints, semantics comments, metric view, grants pattern. |
| `notebooks/` | `00_setup_uc_foundation`, `01_upload_pdfs_to_volume`, `02_build_ontology_chunks_delta`, `03_register_vector_index_pattern`, `99_orchestrator_run_all`. |
| `src/psa_ontology/` | Shared config helpers for catalog/schema paths. |
| `agent/` | Ontology agent system prompt + tool contract (vector + SQL). |
| `Genie Questions/` | Instructions and sample questions for Genie / SQL warehouse. |
| `databricks.yml` | Minimal bundle stub (variables only — extend with jobs if needed). |

## Layers (how to pitch)

1. **Structural foundation (Unity Catalog)** — Entities as **named relational tables** with **PK/FK constraints** and **`RELY`** where supported, so **Photon and agents** use join graph metadata without requiring write-time enforcement.
2. **Manual semantic layer** — **COMMENT** on columns (synonyms in prose), **schemas per domain** (`psa_operations`, `psa_assets`, …), **Metric Views** for KPIs (e.g. delayed berth, terminal turnaround) not buried in dashboard SQL.
3. **Dynamic semantic layer (Mosaic AI)** — **Parse/extract** PDFs (`ai_parse` / `ai_extract` in notebooks), land chunks in **Delta**, **embed + Vector Search**; **Agent** uses retrieval to map user language → **entities/relationships** → **SQL** on the warehouse.

## Quick start (Databricks)

1. Clone or copy this folder into **Workspace → Repos**.
2. Set **Unity Catalog** catalog + schema prefix (default widgets use `main` and `psa_enterprise_ontology` — adjust to your naming; the bundle uses `psa_demo` catalog in variables as an example).
3. Run **`notebooks/99_orchestrator_run_all`** top to bottom with widgets filled, **or** run SQL manually in order `sql/00` → `sql/05`.
4. Generate PDFs locally: `pip install -r requirements.txt && python data/generate_psa_pdfs.py`, then run `01_upload_pdfs_to_volume` to copy into `/Volumes/.../psa_docs/`.

## Prerequisites

- Unity Catalog with permission to create **schemas**, **tables**, **volumes**, **external locations** (as required by your org).
- **SQL Warehouse** (for Metric View queries and Genie).
- **Optional:** Vector Search enabled; Foundation Model APIs for embeddings in the notebook pattern.

## Synthetic data scope

- **Assets:** terminals, berths, cranes, vessels (IMO-linked).
- **Operations:** port calls, crane lifts, container inventory rows.
- **Finance / sustainability:** illustrative tariff lines and emissions snapshots (small, for cross-domain demos).

## Demo story (use with PSA stakeholders)

**Hook.** PSA already runs its **data platform on Databricks**. The new question is **enterprise ontology**: how do humans and AI agree on what a “port call,” “berth delay,” or “container move” means across Finance, Ops, and Sustainability?

**Contrast.** A **fixed product ontology** (e.g. Fabric IQ style) front-loads a vendor-defined graph. A **Unity Catalog–first** approach keeps **truth in the lakehouse**: relational **entities** with **PK/FK metadata** the optimizer and agents understand, **plain-language column semantics**, and **metric views** so KPI definitions are **versioned with the data**. Unstructured PDFs (ops narratives, tariff summaries) are **not the system of record**—they are **continuously indexed** so an **LLM** maps language to **already-governed tables**, rather than inventing a parallel ontology.

**Three-layer talk track.**

1. **Structure** — `psa_assets` / `psa_operations` / `psa_finance` / `psa_sustainability` — domains Agents can scope.
2. **Semantics + metrics** — COMMENTs + `vw_port_call_kpi` + `mv_terminal_kpis` — “delayed berth” and “turnaround” are **defined once**.
3. **Dynamic layer** — PDFs + `ontology_pdf_chunk` + Vector Search + agent instructions → **retrieve → validate joins → SQL** on the warehouse.

**Run order:** `data/generate_psa_pdfs.py` → `notebooks/99_orchestrator_run_all` (or `00` then `01`–`03`) → attach tables to **Genie** using `Genie Questions/genie_space_instructions.md` → configure **Agent** tool routing with `agent/ontology_agent_instructions.md`.

## Disclaimer

Data and port names are **synthetic** for demonstration; not affiliated with PSA Corporation.
