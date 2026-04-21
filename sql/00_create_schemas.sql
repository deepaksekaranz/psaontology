-- PSA Enterprise Ontology Demo — domain-scoped schemas
-- Replace ${CATALOG} before execution (or use notebook substitution).

CREATE SCHEMA IF NOT EXISTS ${CATALOG}.psa_assets
  COMMENT 'Asset & reference data domain: terminals, berths, cranes, vessels (entity backbone).';

CREATE SCHEMA IF NOT EXISTS ${CATALOG}.psa_operations
  COMMENT 'Port operations domain: schedules, berth usage, containers, crane cycles.';

CREATE SCHEMA IF NOT EXISTS ${CATALOG}.psa_finance
  COMMENT 'Commercial / tariff domain: illustrative charges linked to port calls.';

CREATE SCHEMA IF NOT EXISTS ${CATALOG}.psa_sustainability
  COMMENT 'Sustainability domain: emissions and energy use snapshots per call.';

CREATE SCHEMA IF NOT EXISTS ${CATALOG}.psa_ontology
  COMMENT 'Ontology metadata, PDF chunk index, and agent-facing registry tables.';
