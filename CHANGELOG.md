# Changelog

## Unreleased

## 0.2.2 (26 December 2026)

- Fixed: after the admin changed a worker's permissions, the worker's app could go empty and stay empty, even after closing and opening it. The phone throws its copy away to read it again, and a sync that was already on its way then marked the empty copy as up to date. That late reply is now ignored and the work is read again. A phone already left empty reads everything again once, the first time this version opens.
- Switching between inches and centimetres now converts the sizes: 40 in becomes 101.6 cm. Before, the number stayed the same and only the unit changed. The history says "now in centimetres" and no longer lists every part as changed.
- On a phone, drag the Cloths or You page down to refresh now: it sends and reads the team's work, reads what you may do, and checks for a newer app. Before, another phone's change could take up to two minutes to show.
- An open receipt closes by itself when the admin takes receipts away from you.
- Android updates inside the app. Tap the update row on the You page: it downloads with a percentage, checks the file is the published one, and opens Android's installer. You tap Install once. The first time, Android asks you to allow Vonky to install apps. If anything fails it opens the download page, as before.
- 32-bit Android phones get their own package. The phone tells the server which chip it has. Apps already installed are not affected: a request with no chip still gets the 64-bit file.
- On Windows, a receipt can be printed or shared, and web links open in the browser. Before, all three said "Could not open that."
- Desktop: Ctrl+N (Cmd+N on a Mac) adds a cloth and Ctrl+F searches, on Customers and on Cloths, wherever the typing cursor is. Before, they did nothing until you had clicked in the right place.
- Desktop: Esc closes the receipt, the history and an opened cloth. What you typed is kept.
- A receipt closed with the phone's back button is now kept, the same as with the X.
- On Windows the app opens in the middle of the screen, never bigger than it, and cannot be made smaller than 900 by 620, as on the Mac.
- Desktop tables no longer cut off headings, dates, prices and phone numbers. In a small window a column shown elsewhere makes room, and the People table scrolls sideways.

## 0.2.1 (24 December 2026)

- Photos added on Windows, Android and Mac no longer carry the place they were taken. On Windows and Mac they are also made smaller before they are kept, as on the phones: before, they were kept and sent at full size. A picture file that cannot be opened now says so.
- The build on GitHub now also builds the Mac app and puts all the finished apps on the download page itself.
- Android is signed with a new key, made by `api/scripts/android-key.sh`.

## 0.2.0 (24 December 2026)

- Merging to `main` now deploys the server and the browser app to Cloudflare from GitHub, after the server tests pass. It stops if a database change is waiting.
- A build button on GitHub makes the Windows and Android apps, so neither needs setting up on a laptop. It runs only when pressed.
- More for the admin to switch per worker: seeing phone numbers, changing customer details, seeing prices apart from setting them, and seeing receipts apart from making them. The server leaves phone numbers out for anyone without the switch. Changing a thing always brings seeing it. Workers already in a shop keep what they could do; new workers start without phone numbers, prices or receipts.
- A worker who may see receipts but not make them opens a receipt that cannot be changed.
- `api/scripts/import-old.mjs` brings customers from the old app's export into a shop: each person, one cloth called Sizes, and their measurements with earlier sets kept as versions. Running it twice adds nothing. Old photos, invoices, gender and skin tone are not brought over.
- Android and the browser now use a floating pill tab bar like the iPhone's, drawn plainly with no glass.
- The iPhone guide shows real Safari screenshots for each step.
- Vonky now runs in a browser, at `vonky.appmd.dev/app/`, so iPhones can use it without the App Store. It keeps its database and photos in the browser's storage and works offline after the first visit. It uses the plain look, not Apple's glass.
- `vonky.appmd.dev/iphone` shows how to add it to the home screen, and the iPhone button on the download page leads there.
- `api/scripts/web.sh` builds the browser app into the API's `site/` folder.
- Updates: the app checks for a newer version at launch and every six hours. On a Mac, "Update available" in the sidebar downloads it with a progress bar and installs it when you close the app. On phones it shows in Settings after Reduce motion and opens the download page.
- A package is only installed when its fingerprint matches what the server published and it is Vonky inside. The Mac app no longer runs in Apple's sandbox, which it needs to replace itself.
- Download page at `vonky.appmd.dev`, with one button per published app. The Mac sidebar shows a QR code to it.
- `api/scripts/release.mjs` publishes a package so every installed app sees it.
- Live backend set up on Cloudflare: database, photo store and API at `vonky.appmd.dev`.
- Your profile photo and name are saved to your account and follow you to every device.
- Desktop: Customers is a list of people, and a customer's page shows their cloths and their receipts as paper you can open. Faces without a photo are grey with initials. The Mac icon fills its tile.
- Desktop look follows Lumo: sidebar with Hugeicons, its own sign-in and forgot-password pages, a People table with tick boxes, copy buttons that turn into "Copied".
- Typing a name on the new cloth sheet suggests customers you already have.
- The phone app stays upright. It does not rotate.
- Started the Vonky measurement app. The website moved to the `web` branch so this branch can hold the apps and the backend.
- Backend (`api/`): a Cloudflare Worker with D1 and R2. It keeps a ledger of changes where each change is stored once, so sending twice is safe, and stores cloth photos once each. Every request needs a signed-in device and only sees its own shop.
- App (`app/`): one Flutter app for iPhone, Android, Mac and Windows. It saves to the device first and works with no connection. Saving measurements always makes a new version; old ones are kept.
- First screens, built from Stokk's components: clients, a client's cloths, a cloth's measurements and history, and the measure form with "type them in one go".
- Sync between the device and the backend, sent again safely after a lost connection.
- Home is now a grid of cloth photos with search, in place of the client list. Every cloth needs a photo.
- New cloth sheet: photo, name, optional phone number, age group and kind of cloth.
- Cloth photos are saved on the device first, sent to the backend when online, and fetched on other devices. A photo the server refuses no longer holds up the rest.
- Opening a cloth grows it out of its tile as one card, photo and sizes together. Pulling down moves the photo and the sheet together under your finger, then back to the grid.
- Editing saves as you type. There is no Save button. Each visit to the editor makes one new version, or none if nothing changed.
- The editor starts with the parts you used for that kind of cloth before.
- Sync runs by itself. The "Sync now" button is gone.
- Round corners, sheets and pickers redrawn to sit closer to iOS 27. The keyboard no longer covers the box you type in.
- Added `image_picker` 1.2.3 for taking and choosing photos.
- You page: your cover, your photo and your name, each changed with a tap. Kept on this device for now.
- New setting: Reduce motion. Screens change at once, with no sliding or growing.
- You page reworked from open-ui's profile references: full-width cover, photo in the middle, name, and one "Edit profile" sheet for name, photo and cover. Apple's own switch for Reduce motion. The "Waiting to send" row and the status notes are gone, since sending is automatic.
- Sheets now stack: the page steps back under a sheet, and picking a photo opens a second sheet over the first.
- Opening splash: the mark pops in, then lifts away as the shape of the home page rises under it. A tap skips it. With Reduce motion nothing moves.
- Fixed row labels drifting to the middle of a row that has an icon.
- Sign-in: create an account or sign in with email and password, reset a forgotten password with a 6-digit code by email, and log out. Logging out ends access at once and clears this phone.
- Shops: start a shop as admin or join one as a worker with its 8-character group code. The You page shows the shop name, the group code (tap to copy) and your role. An admin can rename the shop.
- Theme: Automatic, Light or Dark, on the You page.
- The Vonky Fashion logo is now in the app, on the splash, the sign-in page and the app icon.
- The cover on the You page is now one fixed Vonky picture. With no photo you show as a plain grey figure.
- Fixed thin lines showing through sheets from the button underneath.
- New cloth has an optional "Amount agreed". It shows on the cloth.
- Receipts: a receipt button at the top right of an opened cloth. The receipt slides out like paper, every part of it can be retyped, lines can be added, and it adds up as you type. Print or share it from the top. Changing the cloth's price on the receipt changes the amount agreed.
- Teams: the You page lists your teams. Join one with its code or start your own, and switch between them. The first time you join, the admin has to let you in.
- For admins, a People page: let in or turn down requests, set what each worker may do (see sizes, change sizes, add cloths, prices, receipts), or take someone out. Changes take effect at once.
- What a worker may not see is no longer sent to their phone. What they may not do is refused by the server.
- The cover on the You page is now the tailoring picture, with the logo in the middle.
- Log out moved to the bottom of the You page and asks one plain question.
- In dark theme the clock and battery are now light.
- Receipts redone: the paper edge and dashes follow the design, there is one item (the cloth), and the plus is gone. It opens with no question and can be edited any time. Sharing, printing or closing keeps what is written as a new version, and earlier versions stay for the admin (clock button). The receipt number belongs to the cloth and never changes. A rubber stamp shows PAID, PART PAID or NOT PAID.
- Android, first pass (not yet run on a device): plain Google-style switch, notes at the bottom, text dialog, flat round buttons and a tab bar with a pill. Print and share for receipts written for Android. iPhone is unchanged.
- Photos now come back after logging out and in. Long lines on the team screens shortened. The clock follows the theme on the tab screens.
- The cloths page is now a staggered grid, like a pinboard: photos have different heights and no two neighbours match. Only tiles near the screen are built.
- Mac: the app may now read a photo you choose from a file window.
- Mac app, first version. It builds and opens. On a wide window: a sidebar instead of the bottom bar, sheets open as a box in the middle, a cloth opens as a panel at the right, and pages keep a readable width. Cmd+N adds a cloth, Cmd+F searches, Esc closes. Adding a photo goes straight to choosing a file. Receipts can be printed and shared with the Mac's own panels. The app is called Vonky and needs macOS 12 or newer.
- Mac app redone to feel like a desktop app: the sidebar runs to the top of the window under the window buttons, with the team name, labelled pages (Customers, Cloths, People) and you at the bottom. New Customers page: a table of every cloth with customer, cloth, phone, amount, sizes saved, receipt and date; click a heading to sort, click a row to open. The You page is two columns: you on the left, team and settings on the right.
