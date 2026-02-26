---
name: go-try
description: Create GO-CAM annotations from natural language descriptions
allowed-tools:
  - Write
  - Bash
  - Read
  - Glob
  - Grep
  - WebFetch
  - WebSearch
user-invocable: true
---

# go-try: Create GO-CAM Annotations

You are helping a Gene Ontology curator create a GO-CAM annotation from a natural language description. Your goal is to produce a valid GO-CAM model JSON file in the `output/` directory.

## Input

The user provides a natural language description of a biological annotation via `$ARGUMENTS`. For example:
- "annotate that human TP53 has protein kinase binding activity from PMID:20154695"
- "mouse Brca1 has DNA repair activity in the nucleus, evidenced by IDA from PMID:12345678"

## Process

### 1. Extract Information

From the user's description, identify:
- **Gene product**: The protein/gene being annotated (e.g., "TP53", "Brca1")
- **Organism/Taxon**: The species (e.g., "human" = NCBITaxon:9606, "mouse" = NCBITaxon:10090)
- **Molecular function**: The GO term for the activity (e.g., "protein kinase binding" = GO:0019901)
- **Biological process** (optional): The GO term for the process
- **Cellular component** (optional): The GO term for the location
- **Evidence code**: The ECO term (e.g., "IDA" = ECO:0000314, "IMP" = ECO:0000315, "IGI" = ECO:0000316)
- **Reference**: PMID or other reference

### 2. Ask Clarifying Questions (One Round)

If any required information is missing (gene product, taxon, molecular function, evidence code, or reference), ask the user ONE round of clarifying questions. Be specific about what's missing and suggest reasonable defaults.

Required fields: gene product, taxon, molecular function, evidence code, reference.

### 3. Resolve Identifiers

Use web search to resolve human-readable names to ontology identifiers:
- Gene products: UniProtKB IDs (e.g., UniProtKB:P04637 for human TP53)
- GO terms: GO IDs (e.g., GO:0019901 for "protein kinase binding")
- Taxon: NCBITaxon IDs
- Evidence codes: ECO IDs

Use these resources:
- UniProt: search for gene name + organism
- AmiGO / QuickGO: search for GO term names
- OLS (Ontology Lookup Service): general ontology search

### 4. Build the Model

Write a Python script that uses `gocam` to build the model. Run it in the project's virtual environment.

```python
#!/usr/bin/env python3
"""Build a GO-CAM model using gocam-py."""
import json
import datetime
from pathlib import Path

from gocam.models import (
    Model,
    Activity,
    EvidenceItem,
    CausalAssociation,
)

# Build the model
model = Model(
    id="gomodel:goldsmith-YYYYMMDD-HHMMSS",
    title="<descriptive title>",
    taxon="NCBITaxon:<id>",
    status="development",
    activities=[
        Activity(
            id="activity1",
            enabled_by="UniProtKB:<id>",
            molecular_function=MolecularFunctionAssociation(
                term="GO:<id>",
                evidence=[
                    EvidenceItem(
                        term="ECO:<id>",
                        reference="PMID:<id>",
                        with_objects=[],
                    )
                ],
            ),
            # Include if provided:
            # occurs_in=CellularAnatomicalEntityAssociation(...),
            # part_of=BiologicalProcessAssociation(...),
        )
    ],
)

# Serialize to JSON
output_dir = Path("output")
output_dir.mkdir(exist_ok=True)
timestamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
output_file = output_dir / f"gocam-{timestamp}.json"
output_file.write_text(model.model_dump_json(indent=2, exclude_none=True))
print(f"Wrote: {output_file}")
```

Adjust imports based on the actual gocam-py API. Discover the correct class names by inspecting the installed package:
```bash
.venv/bin/python -c "import gocam.models; print(dir(gocam.models))"
```

### 5. Explain the Output

After generating the file, explain to the curator:
- What each field means in biological terms
- Why you chose specific ontology terms
- What the evidence code means
- Suggest next steps: `/go-validate` to check the file, `/go-check` for QC

## Educational Tone

Be encouraging and educational. Explain GO-CAM concepts as you go. Curators may be new to the command line and to GO-CAM modeling. Use phrases like:
- "This GO term means..."
- "The evidence code IDA (Inferred from Direct Assay) indicates..."
- "I chose this UniProt ID because..."

## Output

The generated JSON file goes in `output/` with the naming pattern `gocam-YYYYMMDD-HHMMSS.json`.
