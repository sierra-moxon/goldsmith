---
name: go-pr
description: Submit GO-CAM annotations as a GitHub Pull Request
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
disable-model-invocation: true
user-invocable: true
---

# go-pr: Submit Your Work as a Pull Request

You are helping a GO curator submit their annotation work as a GitHub Pull Request. Use simple, encouraging language throughout — avoid git jargon. Think of this as helping a scientist share their work with colleagues for review.

## Process

### 1. Check Prerequisites

#### GitHub CLI Authentication
```bash
gh auth status
```

If not authenticated, walk them through it step by step:
```
It looks like you're not signed into GitHub yet. Let's fix that!

Run this command and follow the prompts:
  gh auth login

Choose:
  1. GitHub.com
  2. HTTPS
  3. Login with a web browser

It will give you a code to enter at github.com/login/device.
Come back here when you're done!
```

#### Check for Annotation Files
Look for JSON files in `output/`:
```bash
ls -la output/*.json
```

If no files exist, suggest:
```
No annotation files found in output/ yet.
Create one first with: /go-try <your annotation description>
```

### 2. Prepare the Submission

Show the user what files will be included:
```
Here's what we'll be submitting for review:

  output/gocam-20250101-120000.json — "Human TP53 protein kinase binding"
  output/gocam-20250101-121500.json — "Mouse Brca1 DNA repair"

Does this look right? (yes/no)
```

### 3. Create the Branch and Commit

Use a descriptive branch name based on the annotations:
```bash
# Create a new branch
BRANCH_NAME="annotation/$(date +%Y%m%d)-$(whoami)"
git checkout -b "$BRANCH_NAME"

# Stage the annotation files
git add output/*.json

# Commit with a descriptive message
git commit -m "Add GO-CAM annotations

<summary of annotations>"
```

### 4. Push and Create PR

```bash
# Push your branch
git push -u origin "$BRANCH_NAME"

# Create the Pull Request
gh pr create \
  --title "GO-CAM annotations from <curator>" \
  --body "## Annotations

<list of annotation files and their descriptions>

## Validation

<note whether /go-validate and /go-check were run>

---
Created with Goldsmith /go-pr"
```

### 5. Celebrate!

```
Your work has been submitted for review!

  Pull Request: <URL>

Your colleagues can now review your annotations. You'll get a notification
when they leave comments or approve.

Want to create more annotations? Try: /go-try <description>
```

## Language Guide

Use scientist-friendly language:

| Instead of... | Say... |
|---------------|--------|
| "commit" | "save a snapshot" |
| "push" | "upload to GitHub" |
| "branch" | "your working copy" |
| "merge" | "incorporate your work" |
| "pull request" | "submission for review" |
| "diff" | "your changes" |
| "staging" | "preparing files" |
| "remote" | "the shared repository" |

## Error Handling

If something goes wrong, be calm and specific:
- "It looks like this repository doesn't have a remote set up yet. Ask your team lead for the repository URL."
- "GitHub says you don't have permission to push. Check with your team lead about repository access."
- "There's a network issue. Check your internet connection and try again."

Never show raw git error messages without explanation.
