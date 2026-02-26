# Service Account Setup

Goldsmith uses Google Cloud Vertex AI to access Claude. You need a service account key to authenticate.

## Obtaining the Key

1. **Ask your team lead** for the shared service account key for the GO annotation project
2. Or download it from the team's shared drive (ask in Slack for the link)

## Installing the Key

1. Save the JSON key file as `setup/service-account.json` in this repository
2. Run `bash setup.sh` -- it will copy the key to the right location and set up environment variables

The key file is gitignored and will never be committed to the repository.

## Manual Configuration

If you prefer to configure manually:

```bash
# Copy key to gcloud config directory
mkdir -p ~/.config/gcloud
cp /path/to/your-key.json ~/.config/gcloud/service-account.json

# Set environment variables (add to your shell profile)
export GOOGLE_APPLICATION_CREDENTIALS="$HOME/.config/gcloud/service-account.json"
export CLAUDE_CODE_USE_VERTEX=1
export ANTHROPIC_VERTEX_PROJECT_ID="go-annotation"
export CLOUD_ML_REGION="us-east5"
export ANTHROPIC_MODEL="claude-opus-4-6"
```
