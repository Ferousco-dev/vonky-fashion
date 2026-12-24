# Vonky agent notes

Measurements for tailors and fashion designers. Short on purpose. Rules live in `RULE.md`; read it first, `OWN-1` and the `DATA-` rules above all.

## Commands
- App checks (run from `app/`): `flutter analyze`, `dart run tool/check.dart`, `flutter test`
- Backend tests (from `api/`, real local server, throwaway database): `node scripts/test.mjs`
- Run the backend locally (from `api/`): `wrangler d1 migrations apply vonky --local --persist-to .wrangler/state`, `node scripts/dev-session.mjs`, then `wrangler dev --port 8791 --persist-to .wrangler/state`
- Run the app on a simulator (from `app/`): `flutter run -d <device id>`; add `--dart-define=VONKY_API=http://127.0.0.1:8791` to sync with the local backend

## Map of the code
- `app/`: the Flutter app for iPhone, Android, Mac and Windows
  - `lib/data/`: device database, the ledger of changes, sync
  - `lib/core/`: brand, layout, shared widgets (ported from Stokk)
  - `lib/features/`: `home` (photo grid), `create` (new cloth sheet), `piece` (opened cloth, editor, history), `measure` (parts, units), `you` (profile, shop, settings), `splash` (opening moment), `auth` (sign-in, shop set-up), `receipt` (paper, print, share), `team` (admin's People page)
  - `lib/app/sync_runner.dart`: syncs by itself; there is no button
  - `packages/uikit_tab_bar/`: Apple's tab bar, a patched copy (see its `PATCHES.md`)
- Publish a Mac release (from `app/`): `FLUTTER_XCODE_ARCHS=arm64 flutter build macos --release --dart-define=VONKY_API=https://vonky.appmd.dev`, zip with `ditto -c -k --keepParent`, then from `api/`: `node scripts/release.mjs macos <version> <zip>`
- Old app data (from `api/`): `node scripts/import-old.mjs <customers.csv> --team <old code>` counts and lists shops; add `--shop <id>` to send, `--live` for the live database (ask the owner first)
- A release: bump `version` in `app/pubspec.yaml` and `appVersion`, merge, then Actions, "Build apps", Run workflow (or `gh workflow run build.yml`). GitHub builds Windows, Android and Mac and puts them on the download page. Do not download the packages to this Mac to publish them
- Merging to `main` deploys the server and browser app (`.github/workflows/deploy.yml`). A new migration is never applied by it: run `wrangler d1 migrations apply vonky --remote` first, with the owner's yes
- Browser app by hand: from `api/`, `sh scripts/web.sh` then `wrangler deploy`. Device-only code sits behind `storage_io.dart` / `storage_web.dart` and `paper_out_device.dart` / `paper_out_web.dart`
- `api/`: the Cloudflare Worker. `src/sync.js` (ledger), `src/photos.js` (R2), `src/auth.js`, `migrations/` (D1)
- `docs/ROADMAP.md`: done, now, next. Update it with every change.
- The website is on the `web` branch, not here.

## Every task
look first -> build -> test -> break each new guard once to prove the test -> check it live -> update `CHANGELOG.md` and `docs/ROADMAP.md` -> report what ran and what didn't.

## Traps
- Build iOS with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.
- `flutter build ios --simulator` fails on Flutter 3.38 with this Xcode ("does not contain architectures"). Use `flutter run -d <simulator id>`.
- Stay on Flutter 3.38.9: the tab bar copy is patched for it. Install packages with `flutter pub get --offline`.
- Port 8787 is often taken on this Mac by another project. Use 8791.
- Hot restart drops the native tab bar: stop and `flutter run` again.
- Apple's glass buttons are drawn above Flutter. Never put one on a moving surface (`VUI-8`).
- The simulator has no camera; test photos with "Choose a photo".
- `api/.dev-token` is a local sign-in token. It is git-ignored; never print or commit it.

## Never
- Secrets in code, logs or chat. Commits to `main`. AI authors or "Generated with" lines. Git hooks or CI checks on pull requests (`OWN-1` allows only the build button and the deploy of `main`).

Mac: `flutter build macos --debug --dart-define=VONKY_API=http://127.0.0.1:8791`, then open `app/build/macos/Build/Products/Debug/Vonky.app`.
