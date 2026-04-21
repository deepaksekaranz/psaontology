-- Managed volume for ontology PDFs and parsed artifacts (path used by notebooks).

CREATE VOLUME IF NOT EXISTS ${CATALOG}.psa_ontology.psa_docs
COMMENT 'Enterprise narrative PDFs + derived parse outputs for vector indexing.';
