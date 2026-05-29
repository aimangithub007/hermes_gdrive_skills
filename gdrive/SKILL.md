---
name: gdrive
description: Google Drive operations via Hermes Agent (no external app needed)
tags: [google-drive, gdrive, drive, productivity]
---

# gdrive Skill

Manage Google Drive files and folders directly from Hermes Agent using the built-in Google Workspace integration. No separate Pi extension or external app required — all operations run through Hermes' internal Python/GWS bridge.

## Overview

This skill provides a focused set of Drive operations: search, get metadata, upload, download, create folder, share, and delete (trash or permanent). It reuses the authentication and API logic from the `google-workspace` skill, so setting up `gdrive` is the same as setting up `google-workspace` once, after which you can use either skill.

### Migration from pi-gdrive
If you were using the `pi-gdrive` extension with a `.env` file, see `references/migration.md` for how to reuse your existing refresh token without re-authenticating.

## Prerequisites

- A Google Cloud project with Google Drive API enabled
- OAuth 2.0 credentials (Client ID, Client Secret, Refresh Token) – obtained once via the setup script
- The `google-workspace` skill must be configured (its setup script creates the required token files).  
  (If you have already set up `google-workspace` for Gmail, Calendar, etc., you can skip setup and jump straight to Usage.)

## Setup Steps (One-Time)

Define a shorthand for the setup script:

```bash
GSETUP="python ${HERMES_HOME:-$HOME/.hermes}/skills/productivity/google-workspace/scripts/setup.py"
```

### Step 0: Check if already set up

```bash
$GSETUP --check
```

If it prints `AUTHENTICATED`, skip to Usage.

### Step 1: Create OAuth credentials (if needed)

Follow the prompts from the agent to provide your OAuth client secret JSON file (see the `google-workspace` skill for detailed instructions).  
The agent will guide you through creating a Google Cloud OAuth client and downloading the JSON.

### Step 2: Get authorization URL

```bash
$GSETUP --auth-url --services drive --format json
```

Copy the `auth_url` from the output, open it in a browser, approve, then copy the full redirect URL back.

### Step 3: Exchange the code

```bash
$GSETUP --auth-code "PASTED_URL_OR_CODE" --format json
```

### Step 4: Verify

```bash
$GSETUP --check
```

Should print `AUTHENTICATED`. Your token is stored at `~/.hermes/google_token.json` and will auto-refresh.

## Usage

Set up a shorthand for the Drive API script:

```bash
GDRIVE="python ${HERMES_HOME:-$HOME/.hermes}/skills/productivity/google-workspace/scripts/google_api.py drive"
```

All commands return JSON (pretty-printed). Use `jq` if you need to parse further.

### Search for files

```bash
$GDRIVE search "quarterly report" --max 10
$GDRIVE search "mimeType='application/pdf'" --raw-query --max 5
```

### Get file metadata

```bash
$GDRIVE get FILE_ID
```

### Upload a local file

```bash
$GDRIVE upload /path/to/report.pdf
$GDRIVE upload /path/to/image.png --name "Logo.png" --parent FOLDER_ID
```

### Slash Commands

- `/gdrive` - List all files in the configured folder
- `/gdrive laporan` - Search for files containing "laporan"
- `/gdrive-info <file_id>` - Get metadata for a specific file
- `/gdrive-upload <path>` - Upload a local file to the folder

### Tools

- `gdrive_list` - List files with search/limit
- `gdrive_info` - Get file info by ID
- `gdrive_upload` - Upload local file(s) to the folder

### Download a file

```bash
$GDRIVE download FILE_ID
$GDRIVE download DOC_ID --output ~/doc.pdf
$GDRIVE download DOC_ID --export-mime text/plain --output ~/doc.txt
```

### Create a folder

```bash
$GDRIVE create-folder "Reports"
$GDRIVE create-folder "Q4" --parent FOLDER_ID
```

### Share a file

```bash
$GDRIVE share FILE_ID --email alice@example.com --role reader
$GDRIVE share FILE_ID --type anyone --role reader   # anyone with link
$GDRIVE share FILE_ID --type domain --domain example.com --role reader
```

### Delete (trash or permanent)

```bash
$GDRIVE delete FILE_ID              # defaults to trash (reversible)
$GDRIVE delete FILE_ID --permanent  # skip trash
```

## References
- `references/migration.md` — Migration from pi-gdrive .env format.

## Scripts
- `scripts/gdrive.sh` — Convenience wrapper for gdrive commands.

## Notes

- The skill uses the same underlying `google_api.py` script as the `google-workspace` skill.  
  If you prefer to invoke via the `gws` CLI (when installed), you can replace `google_api.py` with `gws` in the shorthand above.
- All Drive operations respect rate limits; avoid rapid-fire sequential calls.
- For reversible cleanup, use the default trash (`delete` without `--permanent`).
- To revoke Drive access later, run `$GSETUP --revoke` from the google-workspace setup script.

## Troubleshooting

See the `google-workspace` skill's Troubleshooting table for common auth and API errors.  
Most issues are resolved by re-running the auth flow (`--revoke` then `--auth-url`/`--auth-code`).

---
*Skill created to provide a Drive-only interface while reusing the proven google-workspace backend.*