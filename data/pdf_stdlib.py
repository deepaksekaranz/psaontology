"""Minimal PDF writer (stdlib only) for environments without ReportLab."""

from __future__ import annotations

import zlib
from pathlib import Path


def _escape_pdf_text(s: str) -> str:
    return s.replace("\\", r"\\").replace("(", r"\(").replace(")", r"\)")


def write_text_pdf(path: Path, title: str, lines: list[str]) -> None:
    """Write a one-page PDF with Helvetica text lines."""
    body_parts: list[str] = []
    y = 720
    body_parts.append("BT /F1 11 Tf 72 %d Td" % (y,))
    first = True
    for line in lines:
        if not first:
            body_parts.append("0 -14 Td")
        esc = _escape_pdf_text(line[:120])
        body_parts.append("(%s) Tj" % esc)
        first = False
    body_parts.append("ET")
    content = "\n".join(body_parts).encode("utf-8")
    compressed = zlib.compress(content)

    objects: list[bytes] = []
    objects.append(b"<< /Type /Catalog /Pages 2 0 R >>")
    objects.append(b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>")
    objects.append(
        b"<< /Type /Page /Parent 2 0 R "
        b"/MediaBox [0 0 612 792] "
        b"/Resources << /Font << /F1 5 0 R >> >> "
        b"/Contents 4 0 R >>"
    )
    objects.append(
        b"<< /Length %d /Filter /FlateDecode >>\nstream\n" % len(compressed) + compressed + b"\nendstream"
    )
    objects.append(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>")

    out: list[bytes] = [b"%PDF-1.4\n"]
    offsets = [0]
    pos = len(out[0])
    for i, obj in enumerate(objects, start=1):
        chunk = f"{i} 0 obj\n".encode() + obj + b"\nendobj\n"
        offsets.append(pos)
        pos += len(chunk)
        out.append(chunk)

    xref_pos = pos
    out.append(f"xref\n0 {len(objects)+1}\n".encode())
    out.append(b"0000000000 65535 f \n")
    for off in offsets[1:]:
        out.append(f"{off:010d} 00000 n \n".encode())
    out.append(b"trailer\n")
    out.append(f"<< /Size {len(objects)+1} /Root 1 0 R >>\n".encode())
    out.append(b"startxref\n")
    out.append(f"{xref_pos}\n".encode())
    out.append(b"%%EOF\n")

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(b"".join(out))


def write_all_stdlib(out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    specs: list[tuple[str, str, list[str]]] = [
        (
            "01_enterprise_ontology_narrative.pdf",
            "Enterprise Ontology",
            [
                "Enterprise Ontology — Singapore Hub (Synthetic)",
                "Domains: Operations, Assets, Finance, Sustainability.",
                "Entities: Vessel, PortCall, Terminal, Berth, Container, Crane.",
                "Relationships: PortCall links vessel_id, terminal_id, berth_id;",
                "container call_id to port call; tariff and emissions to call_id.",
                "KPI: turnaround = ATA to ATD hours; delayed berth if ATA > window + 2h.",
                "This aligns with Unity Catalog PK/FK metadata for dynamic SQL agents.",
            ],
        ),
        (
            "02_berth_allocation_schedule.pdf",
            "Berth Allocation",
            [
                "Berth Allocation & Vessel Schedule Coordination",
                "Berth windows align pilot boarding, tugs, and tidal constraints.",
                "Key indicators: ETA vs ATA slip, overlap risk on same berth_code.",
                "fact_port_call holds actuals; dim_terminal, dim_berth add context.",
            ],
        ),
        (
            "03_crane_productivity.pdf",
            "Crane Productivity",
            [
                "Ship-to-Shore Crane Productivity Brief",
                "fact_crane_operation logs lifts with crane_id, call_id, timestamps.",
                "Join dim_crane for crane_type and reach_m benchmarking.",
            ],
        ),
        (
            "04_container_yard_inventory.pdf",
            "Container Yard",
            [
                "Container Yard & Gate Inventory",
                "container_id synonyms: box id, CNTR id → map to semantic column.",
                "inventory_status: IN_YARD, ON_VESSEL, GATED_OUT.",
            ],
        ),
        (
            "05_emissions_shore_power.pdf",
            "Emissions",
            [
                "Emissions & Shore Power Intensity",
                "fact_emissions_snapshot: co2e_metric_tonnes, shore_power_kwh per call.",
                "Join to dim_vessel for vessel_class reporting.",
            ],
        ),
        (
            "06_tariff_commercial_lines.pdf",
            "Tariffs",
            [
                "Port Tariffs & Commercial Charges (Illustrative)",
                "fact_tariff_line: BERTH_DUES, WHARFAGE in SGD linked by call_id.",
            ],
        ),
    ]
    for fname, _title, lines in specs:
        write_text_pdf(out_dir / fname, _title, lines)
