-- Example: query governed measures from the metric view (Runtime 17.2+ with MEASURE() support).

SELECT
  `Terminal`,
  `Vessel Class`,
  MEASURE(`Port Call Count`) AS port_calls,
  MEASURE(`Delayed Berth Count`) AS delayed_berths,
  MEASURE(`Avg Turnaround Hours`) AS avg_turnaround_h
FROM ${CATALOG}.psa_operations.mv_terminal_kpis
GROUP BY ALL
ORDER BY `Terminal`;
