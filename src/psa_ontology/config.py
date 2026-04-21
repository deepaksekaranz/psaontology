"""Catalog/schema resolution for notebooks and local tools."""

from __future__ import annotations

import os
from dataclasses import dataclass


@dataclass(frozen=True)
class OntologyDemoConfig:
    catalog: str = "main"
    schema_assets: str = "psa_assets"
    schema_operations: str = "psa_operations"
    schema_finance: str = "psa_finance"
    schema_sustainability: str = "psa_sustainability"
    schema_ontology: str = "psa_ontology"
    volume_name: str = "psa_docs"

    @property
    def volume_path(self) -> str:
        return f"/Volumes/{self.catalog}/{self.schema_ontology}/{self.volume_name}"

    def fq(self, schema: str, table: str) -> str:
        return f"{self.catalog}.{schema}.{table}"

    @classmethod
    def from_env(cls) -> "OntologyDemoConfig":
        return cls(
            catalog=os.getenv("PSA_CATALOG", "main").strip(),
            schema_assets=os.getenv("PSA_SCHEMA_ASSETS", "psa_assets").strip(),
            schema_operations=os.getenv("PSA_SCHEMA_OPERATIONS", "psa_operations").strip(),
            schema_finance=os.getenv("PSA_SCHEMA_FINANCE", "psa_finance").strip(),
            schema_sustainability=os.getenv("PSA_SCHEMA_SUSTAINABILITY", "psa_sustainability").strip(),
            schema_ontology=os.getenv("PSA_SCHEMA_ONTOLOGY", "psa_ontology").strip(),
            volume_name=os.getenv("PSA_VOLUME_DOCS", "psa_docs").strip(),
        )
