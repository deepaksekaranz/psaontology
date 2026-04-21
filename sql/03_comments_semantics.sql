-- Business semantics: plain-language COMMENT (synonyms embedded) for Genie / AI assistants.

COMMENT ON TABLE ${CATALOG}.psa_assets.dim_vessel IS 'Enterprise asset class Vessel — primary master for oceangoing units calling Singapore.';

COMMENT ON COLUMN ${CATALOG}.psa_assets.dim_vessel.vessel_id IS 'Surrogate vessel key used across ops/finance/emissions. Synonyms: ship key, vessel surrogate id.';
COMMENT ON COLUMN ${CATALOG}.psa_assets.dim_vessel.imo_number IS 'International Maritime Organization number — unique hull id. Synonyms: IMO, ship IMO, vessel registry.';
COMMENT ON COLUMN ${CATALOG}.psa_assets.dim_vessel.vsl_name IS 'Commercial vessel name. Synonyms: ship name, vessel name, name.';
COMMENT ON COLUMN ${CATALOG}.psa_assets.dim_vessel.vessel_class IS 'Hull/service class e.g. ULCS, FEEDER. Synonyms: ship type, asset class.';

COMMENT ON TABLE ${CATALOG}.psa_operations.fact_port_call IS 'Port call / service event — central fact tying vessel to terminal, berth, and schedule actuals.';

COMMENT ON COLUMN ${CATALOG}.psa_operations.fact_port_call.call_id IS 'Unique port call id. Synonyms: port call number, service id, call reference.';
COMMENT ON COLUMN ${CATALOG}.psa_operations.fact_port_call.vessel_id IS 'FK to dim_vessel — ship making this call. Synonyms: ship id, vsl id.';
COMMENT ON COLUMN ${CATALOG}.psa_operations.fact_port_call.eta_scheduled IS 'Expected time of arrival (published schedule).';
COMMENT ON COLUMN ${CATALOG}.psa_operations.fact_port_call.ata_actual IS 'Actual time of arrival (pilot onboard / first line).';
COMMENT ON COLUMN ${CATALOG}.psa_operations.fact_port_call.berth_window_start IS 'Start of contractual berthing window — used for delay rules.';
COMMENT ON COLUMN ${CATALOG}.psa_operations.fact_port_call.atd_actual IS 'Actual time of departure — end of port stay for turnaround KPIs.';

COMMENT ON TABLE ${CATALOG}.psa_operations.fact_container_inventory IS 'Container unit inventory state during / after call — links box to call.';
COMMENT ON COLUMN ${CATALOG}.psa_operations.fact_container_inventory.container_id IS 'Container unit id — often ISO6346-style. Synonyms: box id, unit id, CNTR id.';
COMMENT ON COLUMN ${CATALOG}.psa_operations.fact_container_inventory.call_id IS 'Parent port call — ties yard inventory to vessel visit.';

COMMENT ON COLUMN ${CATALOG}.psa_assets.dim_crane.crane_id IS 'Ship-to-shore crane identifier. Synonyms: STS id, crane name, quay crane.';
COMMENT ON COLUMN ${CATALOG}.psa_assets.dim_berth.berth_id IS 'Berth slot. Synonyms: berth code key, quay berth id.';
COMMENT ON COLUMN ${CATALOG}.psa_assets.dim_terminal.terminal_id IS 'Terminal operating entity. Synonyms: TOS code, terminal key.';
