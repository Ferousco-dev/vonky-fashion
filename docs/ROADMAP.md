# Roadmap

Updated 26 December 2026.

## Done
- Website kept on the `web` branch.
- Backend ledger: push and pull, each change stored once, shops kept apart. Photo storage in R2, stored once each.
- App foundation: device database, ledger, sync.
- Home is a grid of cloth photos with search. Skeleton tiles show while the first sync runs.
- New cloth sheet: photo (required), name, phone number (optional), age group, kind of cloth.
- Photos are kept on the device first and sent when online. Other devices fetch them.
- Opening a cloth: the photo grows from its tile and the sizes come up on a sheet. Pull down to go back.
- Editing with the pen saves as you type. Each editing visit becomes one new version; old ones are kept. History shows them.
- Smart fill: the editor starts with the parts used for that kind of cloth before, or built-in ones (a cap starts with Head). Works offline.
- Sync runs by itself (open, return, after a change, on a timer, with retries). No button.
- You page: full-width cover, photo, name, an Edit profile sheet, and Reduce motion with Apple's switch. No sync rows: sending is automatic. Kept on the device until sign-in exists.
- Stacking sheets across the app (page steps back, sheets pile up).
- Opening splash into the shape of the home page, with a placeholder mark until the owner's logo arrives.

- Accounts: sign up, sign in, forgot password, log out that ends access at once. Shops with admin and worker, group code, shop rename by the admin.
- Theme: automatic, light, dark.
- Vonky Fashion logo in the app and on the icon. Fixed cover and default grey avatar.
- Amount agreed on a cloth.
- Receipts in the print style: editable, adds up, print and share.

- Roles: join requests, the admin's People page, permissions per worker checked by the server, team switching.
- Receipts kept with the cloth as versions, with a stamp.

- Live backend on Cloudflare at `vonky.appmd.dev` (database, photo store, API, download page).
- Updates inside the app on Mac, with progress; update notice on phones; sidebar QR code.
- Windows prints and shares receipts through its own windows, and opens web links (`windows/runner/paper.cpp`). Tried in a small test program, not yet in a built app.
- Profile photo and name follow the account. Desktop customers, customer page, People table, Lumo look.
- Photos on Windows, Android and Mac are tidied by the app itself (`lib/data/tidy_photo.dart`): turned upright, made smaller, and saved without the place they were taken. Not yet seen in a built app.
- Desktop keys (`lib/features/home/home_keys.dart`), Esc, table widths and the Windows window size are fixed and tested. Not yet seen in a built app.
- Drag down to refresh on the phone's Cloths and You pages (`lib/app/pull_refresh.dart`, `Session.refresh`), and pages that close when their permission is removed (`lib/app/while_allowed.dart`, used by the receipt). Tested; not yet tried on a real phone.
- Android updates inside the app (`lib/data/self_update.dart`, `android_install.dart`, `Updater.kt`), and a package for 32-bit phones (`?abi=` on `/releases/latest`). Tested in Dart and on the server; the Kotlin and the real installer have not been tried on a phone.

## Now
- Deploys from GitHub are on: a change to `main` under `api/` or `app/` deploys the server and the browser app.
- Releases are made on GitHub: one button builds Windows, Android and Mac and publishes them. 0.2.2 is the current release (26 December 2026): drag to refresh, Android updates inside the app, Windows print and keys, the fix for a worker's app going empty after a permission change, and inches to centimetres. Android is signed with a new key kept in `~/.vonky` on the owner's Mac; the old `vonky-upload.jks` has no known password. Windows was opened on a real PC on 24 December 2026: sign-in, customers, cloths, sizes, history and sync work; print and share come with the next release. Nobody has opened the Android app. The Cloudflare token in the secrets has every permission: swap it for a narrow one.
- Wider permissions (phone numbers, customer details, seeing or setting prices, seeing or making receipts) are live on the server and in the browser app since 23 December 2026. The owner still has to try the switches with a real worker. The Mac and iPhone apps need a rebuild to show them.
- Old customers: 113 from the old app are in the local test shop. Still to do: the same on live once the owner has a shop there, and decide what to do with the 48 old invoices.
- Mac app: builds, opens and shows sign-in. The layout after sign-in, print and share are written but not yet seen by the builder. Still to do: drag a photo onto the window (needs a new package), menu bar items, a QR welcome page, an installer. Windows must be built on a Windows PC.
- Android pass: plain controls and print/share are written. Still to do: first build (needs a download), run on the Pixel emulator, fix what looks wrong.
- The owner tests roles, teams and receipts on the phone and sends the onboarding design.

## Next, in this order
1. Onboarding screens from the owner's design.
2. Android pass: the same screens in a plain Android look. Print and share need their Android side.
3. Desktop: welcome page, a QR code to get the phone app, installers and updates for Mac and Windows.
4. Live updates: when two people in a shop are online, changes show at once (WebSocket through a Durable Object).
5. Profile sent to the cloud. Shop logo set by the admin.
6. A receipt number that counts up per team. A list of all receipts.
7. Finer match to iOS 27: corners, sheets, controls, with the owner.
8. More than one photo per cloth. Typing sizes in one go.
9. Optional small model on the device, as a download, on top of smart fill.

## Decided
- Smart fill from your own history comes first. A model is an optional extra later.
- Passwords: PBKDF2 (free plan). Weaker than Argon2id against a stolen database; recorded as a risk to revisit if the plan changes.
- The device database is not encrypted. The phone's own lock protects it.
- One session token per sign-in in place of access plus refresh tokens. It is checked on every request, so ending it works at once.
- Sign-in screens are in the app's own style; Lumo's design was not found on this Mac.
- Print and share use the iPhone's own sheets through a small piece of native code, so no new package was added.
- The receipt prints in Menlo, which iPhones already have. The Figma file uses Geist Mono; adding it means a small font download.
- The torn edge and dashes of the receipt are drawn in code, not taken from the Figma file's pictures.

## Cannot be done as asked
- A pop-up when the app is being uninstalled. Phones do not let an app run then. Android can show its own "keep app data" tick box; iPhone cannot. Signing in again brings the work back from the cloud.
- Changing the icon on the home screen to a picture the admin uploads. The logo inside the app can change; the home screen icon is fixed when the app is built.

## Known gaps
- The download page has one Android button, which is the 64-bit package. A 32-bit phone can update inside the app but has no button for its first install yet. The owner decides how the page should offer it.

- Browser app: the sign-in token is kept in the browser's storage (IndexedDB), not in an `HttpOnly` cookie, and the app pages have no Content Security Policy yet. A script injected into the page could read the token. To fix: cookie sessions for the browser app.
- Browser app: first open downloads about 4.2 MB. Safari may clear its saved data after weeks unused; work is safe on the account but the person signs in again.

- Mac release 0.1.0 is published, for Apple-chip Macs only. This macOS's `lipo` fails Flutter's two-chip check, so release builds use `FLUTTER_XCODE_ARCHS=arm64`. Intel Macs need a build from another machine.
- Mac packages are not signed with an Apple Developer ID, so a first download shows Apple's warning. Needs a paid Apple developer account.
- iPhone cannot update itself (Apple's rule); it needs TestFlight or the App Store. Android and Windows still open the download page; in-app install is not built.
- `RESEND_API_KEY` and `MAIL_FROM` are not set on the live backend, so reset emails do not send yet.
- Reset emails need `RESEND_API_KEY` and `MAIL_FROM` set as Cloudflare secrets by the owner. Until then no email is sent.
- The session token is kept in the app's database, not the keychain.
- The single-use mark on a reset code could not be proven with a race locally.
- The receipt, print, share, dark mode, the Teams rows and the People page have not been seen on a device by the builder.
- A worker who switches teams while offline cannot: switching needs the server.
- The admin is not told when someone asks to join; they see it on the People page.
- A team has one admin. There is no way yet to hand a team over or delete it.
- The real D1 database and R2 bucket are not created; everything has run locally.
- Mac, Windows and Android builds have not been run. iPhone comes first.
- Taking a photo with the camera has not been tried (the simulator has none). Choosing a photo works.
- Corner sizes are a best match for iOS 27, not measured. The owner will tune them.
- One photo per cloth for now.
