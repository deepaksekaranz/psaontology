#!/usr/bin/env python3
"""Generate synthetic PSA Marine–style PDFs for ontology + RAG demos (ReportLab if available)."""

from __future__ import annotations

from pathlib import Path

try:
    from reportlab.lib.pagesizes import letter
except ImportError:  # pragma: no cover
    letter = None  # type: ignore
try:
    from reportlab.lib.units import inch
    from reportlab.pdfgen import canvas
except ImportError:  # pragma: no cover
    inch = None  # type: ignore
    canvas = None  # type: ignore

import importlib.util

def _load_stdlib_pdf():
    mod_path = Path(__file__).resolve().parent / "pdf_stdlib.py"
    spec = importlib.util.spec_from_file_location("psa_pdf_stdlib", mod_path)
    mod = importlib.util.module_from_spec(spec)
    assert spec.loader
    spec.loader.exec_module(mod)
    return mod.write_all_stdlib

OUT_DIR = Path(__file__).resolve().parent / "pdf_out"


def _wrap_text(c: canvas.Canvas, text: str, x: float, y: float, max_width: float, line_height: float = 14) -> float:
    """Draw wrapped text; return new y after block."""
    words = text.replace("\n", " \n ").split()
    line: list[str] = []
    cy = y
    for w in words:
        if w == "\n":
            c.drawString(x, cy, " ".join(line))
            line = []
            cy -= line_height
            continue
        trial = (" ".join(line + [w])).strip()
        if c.stringWidth(trial, "Helvetica", 10) <= max_width:
            line.append(w)
        else:
            if line:
                c.drawString(x, cy, " ".join(line))
                cy -= line_height
            line = [w]
    if line:
        c.drawString(x, cy, " ".join(line))
        cy -= line_height
    return cy


def pdf_enterprise_ontology_narrative(path: Path) -> None:
    c = canvas.Canvas(str(path), pagesize=letter)
    w, h = letter
    y = h - 0.75 * inch
    c.setFont("Helvetica-Bold", 16)
    c.drawString(0.75 * inch, y, "Enterprise Ontology — Singapore Hub (Synthetic)")
    y -= 0.35 * inch
    c.setFont("Helvetica", 10)
    body = """
This document describes how PSA Marine digital twin concepts connect in natural language.
Domains. Operations covers vessel schedules, berth occupation, and crane cycles. Assets
covers terminals, berths, cranes, and vessels. Finance covers tariff lines tied to each
port call. Sustainability covers emissions and shore-power consumption per call.

Entities. A Vessel is identified by vessel_id and IMO number. A PortCall is one vessel
visit at a Terminal, occupying a Berth for a time window. Containers are equipment units
tracked in fact_container_inventory and linked to the parent call_id. Cranes are
ship-to-shore assets bound to berths and execute CraneOperations (lifts).

Relationships. Each PortCall is made_by exactly one Vessel (vessel_id). Each PortCall
mooring_at one Berth (berth_id) within one Terminal (terminal_id). Container rows
handled_during the same PortCall via call_id. Tariff lines billed_to PortCall.
Emissions snapshots attribute_to PortCall for GHG reporting.

Asset classes. Vessel classes include ULCS and FEEDER with different turnaround profiles.
Crane types include STS_MEGA and STS_SUPER affecting hourly lift capacity.

Governed KPIs. Terminal turnaround is hours from actual arrival to actual departure.
A delayed berth occurs when actual arrival is more than two hours after the contractual
berthing window start. These rules live in Unity Catalog metric views so AI assistants
and BI tools share one definition.

This narrative aligns with relational keys and foreign key metadata in Unity Catalog so
an LLM can map questions to SQL without a proprietary static ontology SKU.
""".strip()
    y = _wrap_text(c, body, 0.75 * inch, y, w - 1.5 * inch)
    y -= 0.25 * inch
    c.setFont("Helvetica-Oblique", 9)
    c.drawString(0.75 * inch, y, "Synthetic demo content — not an official PSA document.")
    c.showPage()
    c.save()


def pdf_berth_allocation(path: Path) -> None:
    c = canvas.Canvas(str(path), pagesize=letter)
    w, h = letter
    y = h - 0.75 * inch
    c.setFont("Helvetica-Bold", 14)
    c.drawString(0.75 * inch, y, "Berth Allocation & Vessel Schedule Coordination")
    y -= 0.3 * inch
    c.setFont("Helvetica", 10)
    text = """
Berth windows are published to shipping lines and must align with pilot boarding,
tug availability, and tidal constraints. The berthing plan maps vessels to berth_code
within terminal_code. Delays propagate to crane gangs and yard buffer capacity.

Key indicators for planners: ETA vs ATA slip, overlap risk between successive port calls
on the same berth, and maximum draft vs available draft at the quay. When ATA exceeds
the contractual berthing window start by more than two hours, downstream reporting flags
a delayed berth event for terminal performance reviews.

Data lineage: schedule actuals are captured on fact_port_call; dimensional context lives
in dim_terminal, dim_berth, and dim_vessel for joins and ontology-aware AI agents.
""".strip()
    y = _wrap_text(c, text, 0.75 * inch, y, w - 1.5 * inch)
    c.showPage()
    c.save()


def pdf_crane_productivity(path: Path) -> None:
    c = canvas.Canvas(str(path), pagesize=letter)
    y = letter[1] - 0.75 * inch
    c.setFont("Helvetica-Bold", 14)
    c.drawString(0.75 * inch, y, "Ship-to-Shore Crane Productivity Brief")
    y -= 0.3 * inch
    c.setFont("Helvetica", 10)
    text = """
Crane operations are logged as discrete lifts with start and end timestamps per crane_id.
Move types include DISCHARGE and LOAD. Productivity KPIs include gross crane rate
(container moves per crane-hour) and twin-lift utilization where applicable.

Each fact_crane_operation row references call_id so terminal turnaround can be reconciled
with total crane minutes expended. Matching crane_id to dim_crane exposes reach_m and
crane_type for asset-class comparisons between STS_MEGA and STS_SUPER units.
""".strip()
    _wrap_text(c, text, 0.75 * inch, y, letter[0] - 1.5 * inch)
    c.showPage()
    c.save()


def pdf_container_yard(path: Path) -> None:
    c = canvas.Canvas(str(path), pagesize=letter)
    y = letter[1] - 0.75 * inch
    c.setFont("Helvetica-Bold", 14)
    c.drawString(0.75 * inch, y, "Container Yard & Gate Inventory")
    y -= 0.3 * inch
    c.setFont("Helvetica", 10)
    text = """
Containers are identified by container_id (ISO-style). Yard blocks pin physical stacks;
inventory_status tracks whether units are IN_YARD, ON_VESSEL, or GATED_OUT. full_empty
distinguishes revenue-heavy full imports/exports from empty repositioning legs.

Unstructured tickets often mention box id or CNTR id — these synonyms map to container_id
in the semantic layer for Genie and agents.
""".strip()
    _wrap_text(c, text, 0.75 * inch, y, letter[0] - 1.5 * inch)
    c.showPage()
    c.save()


def pdf_emissions_shore_power(path: Path) -> None:
    c = canvas.Canvas(str(path), pagesize=letter)
    y = letter[1] - 0.75 * inch
    c.setFont("Helvetica-Bold", 14)
    c.drawString(0.75 * inch, y, "Emissions & Shore Power Intensity")
    y -= 0.3 * inch
    c.setFont("Helvetica", 10)
    text = """
Sustainability reporting allocates estimated CO2e metric tonnes to each port call.
Where vessels connect to shore power, shore_power_kwh is recorded to credit reduced
auxiliary fuel burn. Reporting_period groups figures for quarterly ESG disclosures.

Analysts join fact_emissions_snapshot to fact_port_call and dim_vessel to describe
emissions intensity by vessel_class and service_lane.
""".strip()
    _wrap_text(c, text, 0.75 * inch, y, letter[0] - 1.5 * inch)
    c.showPage()
    c.save()


def pdf_tariff_commercial(path: Path) -> None:
    c = canvas.Canvas(str(path), pagesize=letter)
    y = letter[1] - 0.75 * inch
    c.setFont("Helvetica-Bold", 14)
    c.drawString(0.75 * inch, y, "Port Tariffs & Commercial Charges (Illustrative)")
    y -= 0.3 * inch
    c.setFont("Helvetica", 10)
    text = """
Tariff lines roll up to each port call for billing. charge_category examples include
BERTH_DUES and WHARFAGE. Amounts are in SGD for this demo. Finance analysts relate
fact_tariff_line to operations facts via call_id to answer margin and cost-to-serve
questions without rekeying data in a proprietary ontology graph.
""".strip()
    _wrap_text(c, text, 0.75 * inch, y, letter[0] - 1.5 * inch)
    c.showPage()
    c.save()


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    if letter is None or canvas is None:
        print("ReportLab not installed — using stdlib minimal PDF writer.")
        _load_stdlib_pdf()(OUT_DIR)
        for p in sorted(OUT_DIR.glob("*.pdf")):
            print(f"Wrote {p}")
        print("Done.")
        return

    writers = [
        ("01_enterprise_ontology_narrative.pdf", pdf_enterprise_ontology_narrative),
        ("02_berth_allocation_schedule.pdf", pdf_berth_allocation),
        ("03_crane_productivity.pdf", pdf_crane_productivity),
        ("04_container_yard_inventory.pdf", pdf_container_yard),
        ("05_emissions_shore_power.pdf", pdf_emissions_shore_power),
        ("06_tariff_commercial_lines.pdf", pdf_tariff_commercial),
    ]
    for name, fn in writers:
        fn(OUT_DIR / name)
        print(f"Wrote {OUT_DIR / name}")
    print("Done.")


if __name__ == "__main__":
    main()
