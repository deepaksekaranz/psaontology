-- Primary / foreign keys with RELY (informational — not enforced on writes; optimizer + agents use graph).
-- If your runtime returns syntax errors on RELY, drop RELY and keep CONSTRAINT only, or use NORELY per account policy.

-- Primary keys
ALTER TABLE ${CATALOG}.psa_assets.dim_terminal DROP CONSTRAINT IF EXISTS pk_dim_terminal;
ALTER TABLE ${CATALOG}.psa_assets.dim_terminal ADD CONSTRAINT pk_dim_terminal PRIMARY KEY (terminal_id);

ALTER TABLE ${CATALOG}.psa_assets.dim_berth DROP CONSTRAINT IF EXISTS pk_dim_berth;
ALTER TABLE ${CATALOG}.psa_assets.dim_berth ADD CONSTRAINT pk_dim_berth PRIMARY KEY (berth_id);

ALTER TABLE ${CATALOG}.psa_assets.dim_vessel DROP CONSTRAINT IF EXISTS pk_dim_vessel;
ALTER TABLE ${CATALOG}.psa_assets.dim_vessel ADD CONSTRAINT pk_dim_vessel PRIMARY KEY (vessel_id);

ALTER TABLE ${CATALOG}.psa_assets.dim_crane DROP CONSTRAINT IF EXISTS pk_dim_crane;
ALTER TABLE ${CATALOG}.psa_assets.dim_crane ADD CONSTRAINT pk_dim_crane PRIMARY KEY (crane_id);

ALTER TABLE ${CATALOG}.psa_operations.fact_port_call DROP CONSTRAINT IF EXISTS pk_fact_port_call;
ALTER TABLE ${CATALOG}.psa_operations.fact_port_call ADD CONSTRAINT pk_fact_port_call PRIMARY KEY (call_id);

ALTER TABLE ${CATALOG}.psa_operations.fact_container_inventory DROP CONSTRAINT IF EXISTS pk_fact_container;
ALTER TABLE ${CATALOG}.psa_operations.fact_container_inventory ADD CONSTRAINT pk_fact_container PRIMARY KEY (container_id);

ALTER TABLE ${CATALOG}.psa_operations.fact_crane_operation DROP CONSTRAINT IF EXISTS pk_fact_crane_op;
ALTER TABLE ${CATALOG}.psa_operations.fact_crane_operation ADD CONSTRAINT pk_fact_crane_op PRIMARY KEY (op_id);

ALTER TABLE ${CATALOG}.psa_finance.fact_tariff_line DROP CONSTRAINT IF EXISTS pk_fact_tariff;
ALTER TABLE ${CATALOG}.psa_finance.fact_tariff_line ADD CONSTRAINT pk_fact_tariff PRIMARY KEY (line_id);

ALTER TABLE ${CATALOG}.psa_sustainability.fact_emissions_snapshot DROP CONSTRAINT IF EXISTS pk_fact_emissions;
ALTER TABLE ${CATALOG}.psa_sustainability.fact_emissions_snapshot ADD CONSTRAINT pk_fact_emissions PRIMARY KEY (snap_id);

-- Foreign keys (RELY)
ALTER TABLE ${CATALOG}.psa_assets.dim_berth DROP CONSTRAINT IF EXISTS fk_berth_terminal;
ALTER TABLE ${CATALOG}.psa_assets.dim_berth
  ADD CONSTRAINT fk_berth_terminal FOREIGN KEY (terminal_id) REFERENCES ${CATALOG}.psa_assets.dim_terminal(terminal_id) RELY;

ALTER TABLE ${CATALOG}.psa_assets.dim_crane DROP CONSTRAINT IF EXISTS fk_crane_berth;
ALTER TABLE ${CATALOG}.psa_assets.dim_crane
  ADD CONSTRAINT fk_crane_berth FOREIGN KEY (berth_id) REFERENCES ${CATALOG}.psa_assets.dim_berth(berth_id) RELY;

ALTER TABLE ${CATALOG}.psa_operations.fact_port_call DROP CONSTRAINT IF EXISTS fk_call_vessel;
ALTER TABLE ${CATALOG}.psa_operations.fact_port_call
  ADD CONSTRAINT fk_call_vessel FOREIGN KEY (vessel_id) REFERENCES ${CATALOG}.psa_assets.dim_vessel(vessel_id) RELY;

ALTER TABLE ${CATALOG}.psa_operations.fact_port_call DROP CONSTRAINT IF EXISTS fk_call_terminal;
ALTER TABLE ${CATALOG}.psa_operations.fact_port_call
  ADD CONSTRAINT fk_call_terminal FOREIGN KEY (terminal_id) REFERENCES ${CATALOG}.psa_assets.dim_terminal(terminal_id) RELY;

ALTER TABLE ${CATALOG}.psa_operations.fact_port_call DROP CONSTRAINT IF EXISTS fk_call_berth;
ALTER TABLE ${CATALOG}.psa_operations.fact_port_call
  ADD CONSTRAINT fk_call_berth FOREIGN KEY (berth_id) REFERENCES ${CATALOG}.psa_assets.dim_berth(berth_id) RELY;

ALTER TABLE ${CATALOG}.psa_operations.fact_container_inventory DROP CONSTRAINT IF EXISTS fk_inv_call;
ALTER TABLE ${CATALOG}.psa_operations.fact_container_inventory
  ADD CONSTRAINT fk_inv_call FOREIGN KEY (call_id) REFERENCES ${CATALOG}.psa_operations.fact_port_call(call_id) RELY;

ALTER TABLE ${CATALOG}.psa_operations.fact_crane_operation DROP CONSTRAINT IF EXISTS fk_op_call;
ALTER TABLE ${CATALOG}.psa_operations.fact_crane_operation
  ADD CONSTRAINT fk_op_call FOREIGN KEY (call_id) REFERENCES ${CATALOG}.psa_operations.fact_port_call(call_id) RELY;

ALTER TABLE ${CATALOG}.psa_operations.fact_crane_operation DROP CONSTRAINT IF EXISTS fk_op_crane;
ALTER TABLE ${CATALOG}.psa_operations.fact_crane_operation
  ADD CONSTRAINT fk_op_crane FOREIGN KEY (crane_id) REFERENCES ${CATALOG}.psa_assets.dim_crane(crane_id) RELY;

ALTER TABLE ${CATALOG}.psa_finance.fact_tariff_line DROP CONSTRAINT IF EXISTS fk_tariff_call;
ALTER TABLE ${CATALOG}.psa_finance.fact_tariff_line
  ADD CONSTRAINT fk_tariff_call FOREIGN KEY (call_id) REFERENCES ${CATALOG}.psa_operations.fact_port_call(call_id) RELY;

ALTER TABLE ${CATALOG}.psa_sustainability.fact_emissions_snapshot DROP CONSTRAINT IF EXISTS fk_em_call;
ALTER TABLE ${CATALOG}.psa_sustainability.fact_emissions_snapshot
  ADD CONSTRAINT fk_em_call FOREIGN KEY (call_id) REFERENCES ${CATALOG}.psa_operations.fact_port_call(call_id) RELY;
