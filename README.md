# Vonky

Local-first measurement app for tailors. One client codebase for phone, desktop and browser, backed by a serverless edge API.

## Architecture

| Part | Where | What it does |
| --- | --- | --- |
| Client | `app/` | One codebase for iOS, Android, macOS, Windows and the browser |
| API | `api/` | Serverless worker at the edge, with a SQL database and object storage for photos |
| Pipelines | `.github/workflows/` | Build, publish and deploy |
| Docs | `docs/`, `RULE.md`, `CHANGELOG.md` | Roadmap, project rules, release notes |

## Data model

- **Append-only ledger.** Every change is an operation: `client.add`, `client.edit`, `garment.add`, `garment.edit`, `measurement.add`, `receipt.add`, `photo.add`. Nothing is updated in place.
- **Version chain.** Each measurement points to the one before it through `parent_id`, so earlier versions are kept and two writers cannot overwrite each other.
- **Idempotent sync.** Operations are pushed to `POST /sync/push` in batches of up to 50 and are unique by `(workspace_id, op_id)`. A batch sent twice is stored once.
- **Local-first.** Writes land on the device first and sync in the background. The app works offline.

## Access control

- Email and password accounts. An admin creates the workspace and an invite code; workers join with it.
- Nine permissions per worker: `see_sizes`, `edit_sizes`, `add_cloths`, `edit_customers`, `see_phones`, `amounts`, `edit_amounts`, `see_receipts`, `receipts`. An edit permission implies its matching see permission.
- Enforced on the server for both writes and reads. For example, `phone` is removed from pulled records for a reader without `see_phones`.
- Access tokens are bound to a session that is checked on every request, so logout and password change end access at once.

## Photos

Photos are turned upright, resized to at most 1600 px on the long side, and re-encoded with no metadata, so location and camera details are never stored or sent.

## Development

Run the API tests from `api/`:

```bash
node scripts/test.mjs
```

Run the client tests and code rules from `app/`:

```bash
flutter test
```

```bash
dart run tool/check.dart
```

The code rules include a 150-line limit per source file and brand colours defined in one place.

## Release and deploy

- **Deploy.** A merge to `main` that touches `api/` or `app/` runs the API tests, builds the browser client and deploys. It stops if a database migration is pending.
- **Release.** Bump the version in `app/pubspec.yaml` and `app/lib/core/app_version.dart`, merge, then run the build workflow. It builds Windows, Android (one signed package per CPU type) and macOS, and publishes them to the download page.

```bash
gh workflow run build.yml --ref main -f publish=true -f mac=true
```

- **Updates.** Clients check `/releases/latest?platform=...` at launch and every six hours. macOS updates itself; phones open the download page.

## Conventions

- No direct commits to `main`. Branch as `type/what-it-fixes`, open a pull request, squash merge.
- Every fix adds a test or a check that would have caught it.
- Errors shown to people are plain messages. Logs are structured and hold no secrets.
