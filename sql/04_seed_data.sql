-- Synthetic seed rows — coherent mini-story: two terminals, vessels, calls, lifts, tariff + emissions.

-- Clear (idempotent re-run)
DELETE FROM ${CATALOG}.psa_sustainability.fact_emissions_snapshot;
DELETE FROM ${CATALOG}.psa_finance.fact_tariff_line;
DELETE FROM ${CATALOG}.psa_operations.fact_crane_operation;
DELETE FROM ${CATALOG}.psa_operations.fact_container_inventory;
DELETE FROM ${CATALOG}.psa_operations.fact_port_call;
DELETE FROM ${CATALOG}.psa_assets.dim_crane;
DELETE FROM ${CATALOG}.psa_assets.dim_berth;
DELETE FROM ${CATALOG}.psa_assets.dim_vessel;
DELETE FROM ${CATALOG}.psa_assets.dim_terminal;
DELETE FROM ${CATALOG}.psa_ontology.relationship_registry;
DELETE FROM ${CATALOG}.psa_ontology.entity_registry;

INSERT INTO ${CATALOG}.psa_assets.dim_terminal VALUES
  ('TERM-TUAS', 'Tuas Mega Terminal', 'TUAS', 'Singapore', 'SG'),
  ('TERM-PPT', 'Pasir Panjang Terminal', 'PPT', 'Singapore', 'SG');

INSERT INTO ${CATALOG}.psa_assets.dim_berth VALUES
  ('BERTH-TUAS-A1', 'TERM-TUAS', 'A1', 'North Quay', 17.5, 400),
  ('BERTH-TUAS-B3', 'TERM-TUAS', 'B3', 'South Quay', 16.0, 366),
  ('BERTH-PPT-C7', 'TERM-PPT', 'C7', 'East Whal', 18.0, 420);

INSERT INTO ${CATALOG}.psa_assets.dim_vessel VALUES
  ('VSL-MAERSK-H7', '9456789', 'Maersk Hyperion', 'ULCS', 'DK', 400, 20000),
  ('VSL-MSC-L5', '9387123', 'MSC Luminosity', 'ULCS', 'LR', 395, 19500),
  ('VSL-FEED-X1', '9321001', 'Feeder Express One', 'FEEDER', 'PA', 172, 2500);

INSERT INTO ${CATALOG}.psa_assets.dim_crane VALUES
  ('CRANE-TUAS-A1-01', 'BERTH-TUAS-A1', 'STS_MEGA', 1, 24),
  ('CRANE-TUAS-A1-02', 'BERTH-TUAS-A1', 'STS_MEGA', 1, 24),
  ('CRANE-PPT-C7-01', 'BERTH-PPT-C7', 'STS_SUPER', 1, 22);

INSERT INTO ${CATALOG}.psa_operations.fact_port_call VALUES
  ('CALL-2026-04001', 'VSL-MAERSK-H7', 'TERM-TUAS', 'BERTH-TUAS-A1', 'VY42E', 'FE-ASIA',
    CAST('2026-04-18 05:00:00' AS TIMESTAMP), CAST('2026-04-18 08:20:00' AS TIMESTAMP),
    CAST('2026-04-18 21:00:00' AS TIMESTAMP), CAST('2026-04-18 20:15:00' AS TIMESTAMP),
    CAST('2026-04-18 06:00:00' AS TIMESTAMP), 'COMPLETED'),
  ('CALL-2026-04002', 'VSL-MSC-L5', 'TERM-TUAS', 'BERTH-TUAS-B3', 'VY88W', 'FE-EUROPE',
    CAST('2026-04-19 02:00:00' AS TIMESTAMP), CAST('2026-04-19 05:45:00' AS TIMESTAMP),
    CAST('2026-04-19 18:00:00' AS TIMESTAMP), NULL,
    CAST('2026-04-19 03:00:00' AS TIMESTAMP), 'BERTHED'),
  ('CALL-2026-04003', 'VSL-FEED-X1', 'TERM-PPT', 'BERTH-PPT-C7', 'VY03F', 'SHORT-SEA',
    CAST('2026-04-20 10:00:00' AS TIMESTAMP), CAST('2026-04-20 09:55:00' AS TIMESTAMP),
    CAST('2026-04-20 16:00:00' AS TIMESTAMP), CAST('2026-04-20 15:40:00' AS TIMESTAMP),
    CAST('2026-04-20 10:30:00' AS TIMESTAMP), 'COMPLETED');

INSERT INTO ${CATALOG}.psa_operations.fact_container_inventory VALUES
  ('MSCU1234567', 'CALL-2026-04001', '45G1', 'TB12', 'FULL', 'IN_YARD', 'T3-R4-C2'),
  ('TEMU7654321', 'CALL-2026-04001', '22G1', 'TB18', 'EMPTY', 'GATED_OUT', NULL),
  ('MSCU9988776', 'CALL-2026-04003', '45G1', 'PA04', 'FULL', 'ON_VESSEL', NULL);

INSERT INTO ${CATALOG}.psa_operations.fact_crane_operation VALUES
  ('OP-0001', 'CALL-2026-04001', 'CRANE-TUAS-A1-01', 'MSCU1234567',
    CAST('2026-04-18 10:00:00' AS TIMESTAMP), CAST('2026-04-18 10:06:00' AS TIMESTAMP), 'DISCHARGE'),
  ('OP-0002', 'CALL-2026-04001', 'CRANE-TUAS-A1-02', 'TEMU7654321',
    CAST('2026-04-18 11:30:00' AS TIMESTAMP), CAST('2026-04-18 11:34:00' AS TIMESTAMP), 'LOAD'),
  ('OP-0003', 'CALL-2026-04003', 'CRANE-PPT-C7-01', 'MSCU9988776',
    CAST('2026-04-20 13:00:00' AS TIMESTAMP), CAST('2026-04-20 13:05:00' AS TIMESTAMP), 'LOAD');

INSERT INTO ${CATALOG}.psa_finance.fact_tariff_line VALUES
  ('TAR-001', 'CALL-2026-04001', 'BERTH_DUES', 12500.00, 'INV-2026-8891'),
  ('TAR-002', 'CALL-2026-04001', 'WHARFAGE', 4800.50, 'INV-2026-8891'),
  ('TAR-003', 'CALL-2026-04003', 'BERTH_DUES', 2100.00, 'INV-2026-9022');

INSERT INTO ${CATALOG}.psa_sustainability.fact_emissions_snapshot VALUES
  ('EM-001', 'CALL-2026-04001', 42.5, 1500.0, '2026-Q2'),
  ('EM-002', 'CALL-2026-04003', 8.2, 220.0, '2026-Q2');

INSERT INTO ${CATALOG}.psa_ontology.entity_registry VALUES
  ('Vessel', 'psa_assets', 'psa_assets.dim_vessel', 'Marine asset — container ship or feeder.', 'ship|vessel|unit'),
  ('PortCall', 'psa_operations', 'psa_operations.fact_port_call', 'Single vessel visit linking schedule and berth.', 'call|visit|service'),
  ('Berth', 'psa_assets', 'psa_assets.dim_berth', 'Mooring location at a terminal.', 'berth|slot|quay'),
  ('Container', 'psa_operations', 'psa_operations.fact_container_inventory', 'Equipment unit TEU/FEU tracked in yard.', 'box|cntr|unit'),
  ('Crane', 'psa_assets', 'psa_assets.dim_crane', 'Crane resource for lift operations.', 'STS|QC|gantry'),
  ('CraneOperation', 'psa_operations', 'psa_operations.fact_crane_operation', 'Single crane lift cycle.', 'lift|move|STS');

INSERT INTO ${CATALOG}.psa_ontology.relationship_registry VALUES
  ('REL-01', 'PortCall', 'Vessel', 'call_made_by', 'fk_call_vessel', 'fact_port_call.vessel_id = dim_vessel.vessel_id'),
  ('REL-02', 'PortCall', 'Berth', 'mooring_at', 'fk_call_berth', 'fact_port_call.berth_id = dim_berth.berth_id'),
  ('REL-03', 'Container', 'PortCall', 'handled_during', 'fk_inv_call', 'fact_container_inventory.call_id = fact_port_call.call_id'),
  ('REL-04', 'CraneOperation', 'PortCall', 'occurs_during', 'fk_op_call', 'fact_crane_operation.call_id = fact_port_call.call_id'),
  ('REL-05', 'TariffLine', 'PortCall', 'billed_to', 'fk_tariff_call', 'fact_tariff_line.call_id = fact_port_call.call_id');
