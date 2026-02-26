---
name: go-validate
description: Validate GO-CAM annotations against the gocam-py/LinkML schema
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
user-invocable: true
---

# go-validate: Validate GO-CAM Annotations

You are helping a GO curator validate their GO-CAM annotation files against the official gocam-py/LinkML schema. You perform dual validation: structural (LinkML) and type/enum (Pydantic).

## Input

The user provides a file path via `$ARGUMENTS`, or if no path is given, scan the `output/` directory for the most recently modified `.json` file.

## Process

### 1. Locate the File

- If `$ARGUMENTS` contains a file path, use that
- Otherwise, find the most recent `.json` file in `output/`
- If no files are found, tell the user to create one first with `/go-try`

### 2. Locate the Schema

Find the gocam schema dynamically:

```bash
SCHEMA_PATH=$(.venv/bin/python -c "import importlib.resources; print(importlib.resources.files('gocam') / 'schema' / 'gocam.yaml')")
```

### 3. LinkML Validation (Structural)

Run `linkml-validate` from the virtual environment:

```bash
.venv/bin/linkml-validate -s "$SCHEMA_PATH" <file.json>
```

This checks:
- Required fields are present
- Field types are correct
- Enums have valid values
- Structure matches the schema

### 4. Pydantic Validation (Type/Enum)

Load the file through the gocam Pydantic model:

```python
#!/usr/bin/env python3
"""Validate a GO-CAM JSON file through the Pydantic model."""
import json
import sys
from pathlib import Path

from gocam.models import Model

file_path = Path(sys.argv[1])
data = json.loads(file_path.read_text())

try:
    model = Model(**data)
    print("Pydantic validation: PASSED")
    print(f"  Title: {model.title}")
    print(f"  Activities: {len(model.activities or [])}")
except Exception as e:
    print(f"Pydantic validation: FAILED")
    print(f"  Error: {e}")
```

### 5. Report Results

Present results clearly:

**If everything passes:**
```
Validation Results for output/gocam-20250101-120000.json
────────────────────────────────────────────────────────
  LinkML schema validation:  PASSED
  Pydantic model validation: PASSED

  Title:      "Human TP53 protein kinase binding"
  Activities: 1
  Status:     development

Your annotation is structurally valid! Next steps:
  /go-check  — Run quality checks (term existence, evidence appropriateness)
  /go-pr     — Submit as a Pull Request
```

**If there are errors:**
Translate each error into plain language with a suggested fix. For example:
- "Missing required field 'taxon'" → "Every GO-CAM model needs a species. Add a taxon like NCBITaxon:9606 (human)."
- "Invalid enum value 'published'" → "Status must be one of: development, production. Use 'development' for work in progress."

## Tone

Be reassuring. Validation errors are normal and expected. Frame them as helpful feedback, not failures. Use language like:
- "Found a couple of things to fix — nothing major!"
- "This is an easy fix..."
- "Almost there!"
