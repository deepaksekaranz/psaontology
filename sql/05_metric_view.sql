-- Wide view for KPI metric definitions (single logical source for UC Metric View).

CREATE OR REPLACE VIEW ${CATALOG}.psa_operations.vw_port_call_kpi
COMMENT 'Flattened port-call grain for governed KPIs: turnaround, delay, commercial tie-ins.'
AS
SELECT
  c.call_id,
  c.vessel_id,
  v.vsl_name,
  v.vessel_class,
  c.terminal_id,
  t.terminal_code,
  c.berth_id,
  b.berth_code,
  c.eta_scheduled,
  c.ata_actual,
  c.etd_scheduled,
  c.atd_actual,
  c.berth_window_start,
  c.voyage_status,
  -- Terminal turnaround (hours in port): ATA → ATD when both present
  CASE
    WHEN c.ata_actual IS NOT NULL AND c.atd_actual IS NOT NULL
    THEN (BIGINT(TO_UNIX_TIMESTAMP(c.atd_actual)) - BIGINT(TO_UNIX_TIMESTAMP(c.ata_actual))) / 3600.0
    ELSE NULL
  END AS terminal_turnaround_hours,
  -- Delayed berth (business rule): ATA more than 2 hours after berth_window_start (or ETA if window null)
  CASE
    WHEN c.ata_actual IS NULL THEN NULL
    WHEN coalesce(c.berth_window_start, c.eta_scheduled) IS NULL THEN NULL
    WHEN c.ata_actual > coalesce(c.berth_window_start, c.eta_scheduled) + INTERVAL 2 HOURS THEN true
    ELSE false
  END AS is_delayed_berth,
  -- Schedule slip vs ETA (hours), operational variance
  CASE
    WHEN c.ata_actual IS NOT NULL AND c.eta_scheduled IS NOT NULL
    THEN (BIGINT(TO_UNIX_TIMESTAMP(c.ata_actual)) - BIGINT(TO_UNIX_TIMESTAMP(c.eta_scheduled))) / 3600.0
    ELSE NULL
  END AS arrival_slip_hours
FROM ${CATALOG}.psa_operations.fact_port_call c
INNER JOIN ${CATALOG}.psa_assets.dim_vessel v ON c.vessel_id = v.vessel_id
INNER JOIN ${CATALOG}.psa_assets.dim_terminal t ON c.terminal_id = t.terminal_id
INNER JOIN ${CATALOG}.psa_assets.dim_berth b ON c.berth_id = b.berth_id;

-- Governed metrics (Databricks Runtime 17.2+ with METRICS YAML; adjust version comment if needed)
CREATE OR REPLACE VIEW ${CATALOG}.psa_operations.mv_terminal_kpis
WITH METRICS
LANGUAGE YAML
AS $$
  version: 1.1
  comment: "PSA marine — delayed berth rate and turnaround time governed in UC (not hidden in dashboard SQL)."
  source: ${CATALOG}.psa_operations.vw_port_call_kpi
  filter: voyage_status IS NOT NULL
  dimensions:
    - name: Terminal
      expr: terminal_code
      comment: "Commercial terminal code"
    - name: Vessel Class
      expr: vessel_class
      comment: "Asset class — ULCS vs FEEDER etc."
    - name: Berth
      expr: berth_code
  measures:
    - name: Port Call Count
      expr: COUNT(DISTINCT call_id)
      comment: "Distinct vessel port calls"
    - name: Delayed Berth Count
      expr: SUM(CASE WHEN is_delayed_berth THEN 1 ELSE 0 END)
      comment: "Calls where ATA > berth window + 2h"
    - name: Avg Turnaround Hours
      expr: AVG(terminal_turnaround_hours)
      comment: "Mean ATA to ATD hours (terminal turnaround)"
    - name: Avg Arrival Slip Hours
      expr: AVG(arrival_slip_hours)
      comment: "Mean ETA vs ATA variance in hours"
$$;
