---
name: go-check
description: Run quality checks on GO-CAM annotations beyond schema validation
allowed-tools:
  - WebFetch
  - WebSearch
  - Read
  - Bash
  - Glob
  - Grep
user-invocable: true
---

# go-check: Quality Control for GO-CAM Annotations

You are helping a GO curator run quality checks on their GO-CAM annotation that go beyond schema validation. These are semantic and biological checks that ensure the annotation is high quality.

## Input

The user provides a file path via `$ARGUMENTS`, or if no path is given, scan the `output/` directory for the most recently modified `.json` file.

## Process

### 1. Load the Annotation

Read the JSON file and parse it to understand the annotation content.

### 2. Run Quality Checks

Perform each check and report results as a checklist:

#### GO Term Existence
For every GO term in the annotation (molecular function, biological process, cellular component):
- Verify the term exists by checking the GO API: `https://api.geneontology.org/api/ontology/term/{GO_ID}`
- Verify it is not obsolete
- Report the term label for human verification

#### Evidence Code Appropriateness
- Verify ECO terms are valid by searching OLS or the ECO ontology
- Flag if an experimental evidence code (IDA, IMP, IGI, IPI, IEP) is used without a PMID
- Flag if IEA (electronic annotation) is used — this is typically for automated pipelines, not manual curation

#### Taxon Consistency
- Verify the taxon ID exists
- Check that the gene product (UniProtKB ID) matches the declared taxon
- Use UniProt API: `https://rest.uniprot.org/uniprotkb/{ID}.json` to check organism

#### Structural Completeness
- Every activity should have an `enabled_by` (gene product)
- Every activity should have a `molecular_function`
- Every assertion should have at least one evidence item
- Every evidence item should have a reference

#### Overly Generic Terms
Flag these commonly overused GO terms with suggestions for more specific alternatives:
- GO:0005515 (protein binding) — "Consider a more specific binding term"
- GO:0003824 (catalytic activity) — "What type of catalytic activity?"
- GO:0005575 (cellular_component) — "Can you specify a more precise location?"
- GO:0008150 (biological_process) — "Which biological process?"
- GO:0003674 (molecular_function) — "What molecular function does this gene product perform?"

### 3. Report as Checklist

Present results as a clear checklist:

```
Quality Checks for output/gocam-20250101-120000.json
─────────────────────────────────────────────────────

GO Terms
  [PASS] GO:0019901 (protein kinase binding) — exists, not obsolete
  [PASS] GO:0005634 (nucleus) — exists, not obsolete

Evidence
  [PASS] ECO:0000314 (direct assay) with PMID:20154695

Taxon
  [PASS] NCBITaxon:9606 (Homo sapiens)
  [PASS] UniProtKB:P04637 matches declared taxon

Structure
  [PASS] All activities have gene products
  [PASS] All activities have molecular functions
  [PASS] All assertions have evidence

Specificity
  [WARN] No issues found — your terms are appropriately specific!

Summary: 7/7 checks passed, 0 warnings
Your annotation looks great! Ready for /go-pr when you're satisfied.
```

For failures, explain what's wrong and how to fix it. Be specific and actionable.

## Tone

Be thorough but encouraging. Quality checks are about making good annotations even better. Use language like:
- "Looking good overall! Just one thing to consider..."
- "This is a common issue — here's how to fix it..."
- "Nice choice of evidence code!"
