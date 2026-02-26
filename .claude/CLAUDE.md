# Goldsmith (GO-Linked-Data-Smithery)

## Project Overview

Goldsmith provides tiny, specialized Claude Code skills for Gene Ontology (GO) curators.
Instead of a monolithic curation interface, curators invoke skills one at a time from the
terminal to create, validate, and submit GO-CAM (Gene Ontology Causal Activity Models)
annotations.

## Key Technologies

- **gocam-py** -- Python library for building GO-CAM models (PyPI: `gocam`)
- **LinkML** -- Schema language used by gocam-py; `linkml-validate` validates instances
- **mkdocs-material** -- Documentation site generator

## Conventions

- **Skills live in**: `.claude/skills/<skill-name>/SKILL.md`
- **Output directory**: `output/` -- all generated annotation files go here
- **Virtual environment**: `.venv/` -- created by `setup.sh`
- **Docs source**: `src/docs/` -- MkDocs source files

## Finding the gocam Schema

The gocam schema is bundled inside the `gocam` Python package. Locate it dynamically:

```python
import importlib.resources
import json

# Get the schema path
schema_path = importlib.resources.files("gocam") / "schema" / "gocam.yaml"

# For linkml-validate CLI usage:
# linkml-validate -s $(python -c "import importlib.resources; print(importlib.resources.files('gocam') / 'schema' / 'gocam.yaml')") <file.json>
```

## GO-CAM Entity Taxonomy

When building models with gocam-py, these are the core entities:

- **Model** -- Top-level container for a GO-CAM. Has an `id`, `title`, `status`, `taxon`, and contains activities.
- **Activity** -- Represents a molecular function performed by a gene product. Links a gene product (via `enabled_by`) to a molecular function term, with optional biological process, cellular component, and causal relationships.
- **CausalAssociation** -- Directed relationship between two activities (e.g., "activity A positively regulates activity B"). Uses RO relation terms.
- **EvidenceItem** -- Supports an assertion with an evidence code (ECO term) and a reference (e.g., PMID).

## Skill Summary

| Skill | Purpose | Invocation |
|-------|---------|------------|
| go-try | Create annotations from natural language | `/go-try <description>` |
| go-validate | Validate against gocam-py/LinkML schema | `/go-validate [file]` |
| go-check | QC checks beyond schema validation | `/go-check [file]` |
| go-pr | Submit work as a GitHub PR | `/go-pr` |
