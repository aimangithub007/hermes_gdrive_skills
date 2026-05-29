# Migrating from pi-gdrive to Hermes gdrive

If you were previously using the `pi-gdrive` extension (which uses a `.env` file), you can migrate your credentials to the native Hermes `google-workspace` backend without re-authenticating in the browser.

## Step 1: Extract credentials
Open your `~/.pi/gdrive.env` or similar file and find these values:
- `GDRIVE_CLIENT_ID`
- `GDRIVE_CLIENT_SECRET`
- `GDRIVE_REFRESH_TOKEN`

## Step 2: Create Hermes Credential Files
The `google-workspace` skill (which `gdrive` uses) expects two files in `~/.hermes/`:

### google_client_secret.json
```json
{
  "installed": {
    "client_id": "YOUR_CLIENT_ID",
    "project_id": "hermes-gdrive-migration",
    "auth_uri": "https://accounts.google.com/o/oauth2/auth",
    "token_uri": "https://oauth2.googleapis.com/token",
    "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
    "client_secret": "YOUR_CLIENT_SECRET",
    "redirect_uris": ["http://localhost"]
  }
}
```

### google_token.json
**Important:** Use ONLY the scopes you actually have permission for. If you only granted Drive access, do not include Gmail/Calendar scopes or the refresh will fail with `invalid_scope`.

```json
{
  "token": null,
  "refresh_token": "YOUR_REFRESH_TOKEN",
  "token_uri": "https://oauth2.googleapis.com/token",
  "client_id": "YOUR_CLIENT_ID",
  "client_secret": "YOUR_CLIENT_SECRET",
  "scopes": [
    "https://www.googleapis.com/auth/drive"
  ],
  "expiry": "2020-01-01T00:00:00Z",
  "type": "authorized_user"
}
```

## Step 3: Verify
Run the check command:
```bash
python3 ~/.hermes/skills/productivity/google-workspace/scripts/setup.py --check
```
It should say `AUTHENTICATED`.
