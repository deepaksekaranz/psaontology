-- Core dimensional and fact tables. FKs added in 02_constraints_rely.sql for clarity / ordering.

-- ── psa_assets: dimensions ───────────────────────────────────────────────────

CREATE OR REPLACE TABLE ${CATALOG}.psa_assets.dim_terminal (
  terminal_id STRING NOT NULL,
  terminal_name STRING NOT NULL,
  terminal_code STRING NOT NULL,
  region STRING NOT NULL,
  country STRING NOT NULL
) USING DELTA
COMMENT 'Marine container terminal dimension. Primary commercial operating unit for berth allocation.';

CREATE OR REPLACE TABLE ${CATALOG}.psa_assets.dim_berth (
  berth_id STRING NOT NULL,
  terminal_id STRING NOT NULL,
  berth_code STRING NOT NULL,
  quay STRING,
  max_draft_m DOUBLE,
  max_loa_m INT
) USING DELTA
COMMENT 'Berth / quay slot where a vessel moors. Links to terminal.';

CREATE OR REPLACE TABLE ${CATALOG}.psa_assets.dim_vessel (
  vessel_id STRING NOT NULL,
  imo_number STRING NOT NULL,
  vsl_name STRING NOT NULL,
  vessel_class STRING NOT NULL,
  flag_state STRING,
  loa_m INT,
  teu_capacity INT
) USING DELTA
COMMENT 'Ocean-going container vessel. IMO number is the international immutable id.';

CREATE OR REPLACE TABLE ${CATALOG}.psa_assets.dim_crane (
  crane_id STRING NOT NULL,
  berth_id STRING NOT NULL,
  crane_type STRING NOT NULL,
  num_spreader INT,
  reach_m INT
) USING DELTA
COMMENT 'Ship-to-shore or gantry crane tied to a berth for cargo moves.';

-- ── psa_operations: facts ───────────────────────────────────────────────────

CREATE OR REPLACE TABLE ${CATALOG}.psa_operations.fact_port_call (
  call_id STRING NOT NULL,
  vessel_id STRING NOT NULL,
  terminal_id STRING NOT NULL,
  berth_id STRING NOT NULL,
  voyage_no STRING,
  service_lane STRING,
  eta_scheduled TIMESTAMP NOT NULL,
  ata_actual TIMESTAMP,
  etd_scheduled TIMESTAMP,
  atd_actual TIMESTAMP,
  berth_window_start TIMESTAMP,
  voyage_status STRING NOT NULL
) USING DELTA
COMMENT 'One row per vessel port call: schedule vs actuals, berth binding.';

CREATE OR REPLACE TABLE ${CATALOG}.psa_operations.fact_container_inventory (
  container_id STRING NOT NULL,
  call_id STRING NOT NULL,
  iso_type STRING NOT NULL,
  yard_block STRING,
  full_empty STRING NOT NULL,
  inventory_status STRING NOT NULL,
  stack_pos STRING
) USING DELTA
COMMENT 'Container units associated with a port call (yard / gate view).';

CREATE OR REPLACE TABLE ${CATALOG}.psa_operations.fact_crane_operation (
  op_id STRING NOT NULL,
  call_id STRING NOT NULL,
  crane_id STRING NOT NULL,
  container_id STRING,
  lift_start_ts TIMESTAMP NOT NULL,
  lift_end_ts TIMESTAMP NOT NULL,
  move_type STRING NOT NULL
) USING DELTA
COMMENT 'Quay crane lift — links call, crane, optional container for cycle analytics.';

-- ── psa_finance ─────────────────────────────────────────────────────────────

CREATE OR REPLACE TABLE ${CATALOG}.psa_finance.fact_tariff_line (
  line_id STRING NOT NULL,
  call_id STRING NOT NULL,
  charge_category STRING NOT NULL,
  amount_sgd DECIMAL(18,2) NOT NULL,
  invoice_ref STRING
) USING DELTA
COMMENT 'Illustrative tariff / charge line per vessel call (SGD).';

-- ── psa_sustainability ──────────────────────────────────────────────────────

CREATE OR REPLACE TABLE ${CATALOG}.psa_sustainability.fact_emissions_snapshot (
  snap_id STRING NOT NULL,
  call_id STRING NOT NULL,
  co2e_metric_tonnes DOUBLE NOT NULL,
  shore_power_kwh DOUBLE,
  reporting_period STRING
) USING DELTA
COMMENT 'Estimated CO2e intensity and shore-power usage per call for GHG reporting.';

-- ── psa_ontology ─────────────────────────────────────────────────────────────

CREATE OR REPLACE TABLE ${CATALOG}.psa_ontology.entity_registry (
  entity_name STRING NOT NULL,
  business_domain STRING NOT NULL,
  uc_fqn STRING NOT NULL,
  description STRING,
  synonyms STRING
) USING DELTA
COMMENT 'Curated registry mapping business entity names to UC tables (manual + LLM-assisted).';

CREATE OR REPLACE TABLE ${CATALOG}.psa_ontology.relationship_registry (
  relationship_id STRING NOT NULL,
  from_entity STRING NOT NULL,
  to_entity STRING NOT NULL,
  verb_phrase STRING NOT NULL,
  uc_constraint_hint STRING,
  join_sql_hint STRING
) USING DELTA
COMMENT 'Directed relationships for agents: validates join paths against PK/FK metadata.';
