# RULE.md

The rules for everyone who works on this project: people and coding agents alike. Every pull request is reviewed against it.

**How rules work**
- Give each rule a stable id like `SEC-3` when copying this template into a project. Ids are never reused or renumbered; a retired rule is marked *Retired* and stays.
- Change a rule through a pull request that says why. When rules seem to conflict, ask.
- Keep this file current: a correction, a new kind of review finding or a lasting decision becomes a rule in the same pull request.
- If a script can catch a mistake, add the check (lint rule, check script pattern, type or test) instead of only writing a rule. Checks run before every push and in CI.

## This project's own choices (they win over the rules below)

- **OWN-1** No git hooks and no CI. This is the owner's own project and he tests it himself (decided 23 December 2026). Checks are run by hand before a push: see `CLAUDE.md`. This replaces TEST-9 and the "before every push and in CI" line above. Two workflows are allowed (decided 23 December 2026). `.github/workflows/build.yml` builds the Windows, Android and Mac apps and publishes them to the download page; it starts only when the owner presses the button, and it never publishes an Android app signed with a throwaway key. `.github/workflows/deploy.yml` sends `main` to Cloudflare when `main` changes: it runs the server tests first, and it never changes the live database. If a database change is waiting it stops, and the owner applies it by hand. No other workflow, and no checks on pull requests.
- **OWN-2** The website lives on the `web` branch. Its files also stay on `main` until the live site is pointed at `web`; do not remove them before then. The apps (`app/`) and the backend (`api/`) live on `main`.

## Vonky: data

- **DATA-1** A measurement is never changed or removed. Saving makes a new version that points at the one it started from. No code may `UPDATE` or `DELETE` a row in `measurements`, on the device or on the server.
- **DATA-2** Every change is an op with its own key (`op_id`), made once on the device. The device writes it to its own ledger first, then sends it. The server stores each key once per shop, so a repeat send changes nothing.
- **DATA-3** The app works with no connection. A screen reads and writes the device database only; it never waits for the network.
- **DATA-4** The same code (`applyOp`) turns an op into rows whether it was made here or came from another device, and running it twice gives the same result.
- **DATA-5** Everything belongs to one shop (workspace). Every server query and every photo key is scoped to the signed-in shop.
- **DATA-6** A photo is stored once under its id and never replaced.
- **DATA-7** A photo is written to the device first and sent later. A photo the server refuses (too big, wrong type) is marked refused and never blocks the rest of the queue.
- **DATA-8** A draft is not a version. Leaving the editor with nothing changed adds no version; with changes it adds exactly one.
- **DATA-11** Changing the unit converts the sizes on the form (`toUnit`, to two decimals) and saving makes a new version, as always. Versions are compared as lengths, so a change of unit alone shows as that and nothing else.
- **DATA-9** Smart fill reads the device only: parts from the last cloth of the same kind, else the built-in rules in `measure/parts.dart`, else the standard parts. It works offline and needs no model.
- **DATA-10** Your profile (name, photo, cover) and settings live on the device in `Prefs` until sign-in exists. A picture that is replaced has its file deleted. An empty name is never saved.

## Vonky: code

- **CODE-1** No Dart file over 150 lines. Split by job. `dart run tool/check.dart` fails on it.
- **CODE-2** Folders: `app/lib/app` (frame, tabs), `app/lib/core` (brand, motion, layout, shared widgets), `app/lib/data` (device database, ledger, sync), `app/lib/features/<name>` (one folder per screen).
- **CODE-3** Colours only in `core/brand/colors.dart`; curves and durations only in `core/motion/springs.dart`. `tool/check.dart` fails on a colour set anywhere else.
- **CODE-4** The backend is plain JavaScript with no packages. Adding one needs the owner's yes.

## Vonky: design

- **VUI-1** iPhone uses Apple's own controls where they stay still (tab bar, the plus on the home page, alerts, the photo picker). Android is the same layout drawn flat, with no glass.
- **VUI-2** Font is Satoshi. The brand is black on white.
- **VUI-3** Wide screens (700 points or more) get more columns or two panes. Never just stretch the phone layout.
- **VUI-4** Row labels, titles and buttons stay on one line; long values are cut with an ellipsis.
- **VUI-5** We study `open-ui` for how things move and write our own code. We never copy its files or another app's artwork.
- **VUI-6** Corner sizes come from `Radii` in `core/brand/radii.dart`, never typed into a screen. They are our best match for iOS 26 and 27 and the owner will tune them.
- **VUI-7** Sheets open with `showSheet` (`core/layout/sheet.dart`), not Flutter's own sheet, whose corners are from older iOS. A sheet has an X on the left, a title, a tick on the right, and can be pulled down.
- **VUI-8** Anything that slides, grows or is dragged uses buttons we draw (`RoundButton`), not Apple's glass buttons. Glass buttons are drawn above the app, so they lag behind moving surfaces and show through sheet corners. A glass button that sits under a sheet hides while `coveringTabs` is above zero.
- **VUI-9** The keyboard never covers the box being typed in. Scroll areas end above the keyboard.
- **VUI-10** The home page is a plain grid of photos in equal tiles, two across on a phone. Every cloth has a photo; one cannot be saved without it.
- **VUI-11** No Save button and no "Sync now" button. Typing saves a draft at once; leaving the editor turns it into one new version. Sync runs by itself on open, on return to the app, after a change, and on a timer, with retries.
- **VUI-12** While the first sync is running on an empty device, show skeleton tiles, not a spinner or a blank page.
- **VUI-13** An opened cloth is one card: photo on top, sizes under it. It grows out of its tile and shrinks back into it (`GrowFrom`); the sheet never slides in on its own. Pulled down, the card stays under the finger for as long as it is held (`PullAway` reads the finger itself). It closes past 140 points or on a flick, and settles back otherwise.
- **VUI-14** "Reduce motion" on the You page counts the same as the phone's own setting. Screens ask `MediaQuery.disableAnimationsOf` and nothing else.
- **VUI-15** A screen that shows the profile or a setting listens to `Prefs.changed`. A `const` widget that reads them will not refresh.
- **VUI-16** Sheets stack. Open every sheet with `showSheet` (or `showChoices` for a short
  list to pick from), never an action sheet. The page steps back under the first sheet
  and a sheet steps back under the next.
- **VUI-17** Switches are Apple's own (`AppSwitch`). Never draw one.
- **VUI-18** Sending to the cloud is automatic, so no screen shows a "waiting to send"
  row or a sync button. Log out sits on the You page, asks first, and warns when
  work has not been sent yet.
- **VUI-19** The logo is drawn only in `core/brand/mark.dart`, from the owner's
  Vonky Fashion mark. The app icon is made from it with `tool/make_icon_test.dart`.
  The splash stays skippable with a tap.
- **VUI-20** A `Stack` or `Column` child that must be full width says so
  (`width: double.infinity`). The cover once shrank to the photo's width.
- **VUI-21** A native Apple button is never used on a page that can sit under a
  sheet: it is drawn above the sheet and shows through as lines. `MainButton` is
  drawn by the app.
- **VUI-22** Paper (receipts) is always white with dark print, in light and dark.
  Its colours are `paper`, `paperInk`, `paperShadow`.
- **VUI-23** The cover on the You page is one fixed picture for everyone
  (`assets/cover/cover.jpg`), with the mark drawn over its middle. With no photo, a person shows as the plain grey
  figure Apple uses, never a letter.
- **ACC-1** One opaque session token per sign-in, stored hashed and checked on
  every request. Sign out and password reset end it at once. Risk on record: the
  app keeps the token in its local database, not the keychain.
- **ACC-2** Sign-in gives the same answer for a wrong password and an unknown
  email. Reset codes: 6 digits, hashed, 10 minutes, 5 tries, single use.
- **ACC-3** Only an admin changes the shop. The server checks the role; the app
  only hides the control.
- **MON-1** Money is whole naira, 0 to a billion, checked on the server and on the
  device. When two people change an amount, the newest change wins whatever
  order the changes arrive in.
- **ROLE-1** Joining a team with its code is a request. Only that team's admin
  lets the person in, in one guarded update. After that the code, or a switch,
  goes straight in.
- **ROLE-2** What a worker may do is a list the admin sets (`api/src/perms.js`).
  The server checks it on every change sent and leaves out of every reply what
  the person may not see. The app only hides controls. Every permission has a
  test for allowed, refused, and refused after being switched off. Seeing and
  changing are separate switches, and changing brings seeing with it
  (`tidyPerms` on the server, `flipPerm` in the app). A new permission goes in
  both lists in the same order, and in a group in `permGroups`.
- **ROLE-3** A change the server refuses is undone on the phone and the person is
  told. When permissions change, the phone throws away its copy of the team's
  work and reads it again, keeping what has not been sent.
- **ROLE-5** Each time the phone throws its copy away it counts it (`Ledger.restarts`). A reply from the server that was asked for before that is dropped, never used to say how far the phone has read. Anything new that empties the copy raises the count too.
- **ROLE-4** One team's work never shows in another. Every row on the server
  carries its team's id, and the phone clears its copy when you switch. Switching
  is refused while work is unsent.
- **RCP-1** A cloth has one receipt number. The receipt can be edited at any
  time with no question asked. Sharing, printing or closing keeps what is written
  as a new version, only if it changed. Versions are only ever added, and the
  admin can look at the earlier ones.
- **VUI-24** Log out is the last row on the You page and asks one plain question.
- **VUI-25** The clock and battery are light on a dark app and dark on a light one.
- **VUI-26** A sentence on a screen fits on one line of a phone. If it wraps,
  shorten it.
- **VUI-27** Anything drawn by Apple (glass buttons, switch, toast, alert, tab
  bar) has a plain version for Android behind `plainLook`
  (`core/platform/plain.dart`). New native iOS widgets get one too.
- **VUI-28** The cloths grid is staggered (`features/home/stagger.dart`): each
  tile goes under the shortest column and never matches the height of the one
  before it. A cloth keeps its shape by its id.
- **VUI-29** A window 700 or wider is a desktop (`core/layout/wide.dart`):
  sidebar, sheets as a box in the middle, a cloth as a panel at the right, and
  pages held to a readable width with `Narrow`. Widget tests about phone
  behaviour set a phone-sized screen first.
- **VUI-30** Desktop screens live in `app/lib/desk/`: `DeskShell` (sidebar and
- **VUI-31** The app only installs an update whose SHA-256 matches the published one and which is Vonky inside (bundle id on the Mac, package name on Android). Nothing is swapped while the app is open. Links the app opens are `http(s)` only.
- **VUI-32** Phones stay in portrait.
- **VUI-33** The app must also build for the browser. No `dart:io`, files or native calls outside the `_io`, `_device`, `mac_` and `android_` files; reach them through the shared seams.
- **VUI-34** On Android the fingerprint is checked twice: in Dart before the install step (`SelfUpdate.run`, tested) and again in Kotlin (`Updater.kt`) just before Android's installer opens. The Kotlin side only takes a file inside `cache/updates`, deletes one that fails, and lends it read-only. No test runs the Kotlin, so a change there is read line by line and tried on a phone. The person always taps Install: never look for a way round that.
- **REL-1** Android has one package per chip. The 64-bit one is the `android` line in the list of releases and the 32-bit one is `android-armeabi-v7a`. `/releases/latest?platform=android` with no `abi` must keep returning the 64-bit package, because installed apps ask that way. A chip with nothing published gets no update, never another chip's file.
  pages), the customers table, the two-column profile. Tables leave out columns
  the person may not see (prices, receipts).



## How we work

- **HOW-1** Ask before product, architecture or design decisions. Never quietly decide something unclear. Show the real trade-offs.
- **HOW-2** Do only what the task asks. No extra features, no drive-by refactors.
- **HOW-3** Confirm before anything hard to undo: breaking an API, a URL or data, deleting things, production changes.
- **HOW-4** If you're blocked or unsure, say so early.
- **HOW-5** When you finish, say what changed, what you tested, and what you didn't do or couldn't check.

## Git and pull requests

- **GIT-1** Never commit or push to `main`. Always: branch, commit, push, open a pull request.
- **GIT-2** Branch names: `type/what-it-fixes`, lowercase with dashes, at most 50 characters (`fix/login-timeout`, `feat/streak-engine`). Types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, security.
- **GIT-3** Never name a branch after a tool, person or session (`claude/...`, `agent-...`, `codex-...`), and never vague (`fix/update`, `wip`).
- **GIT-4** Commit messages: `type: what changed`, at most 72 characters, no full stop. Add a body only when the why isn't obvious.
- **GIT-5** **Never add Claude or any AI as author or co-author.** No `Co-Authored-By` lines and no "Generated with" footers in commits or pull requests. This overrides any default attribution setting.
- **GIT-6** Pull requests are small and about one thing. The description says what changed, why, how it was tested, and what to look at closely.
- **GIT-7** Squash merge after an approving review and green CI. Delete the branch after.
- **GIT-8** Never force push to shared branches or rewrite history others have pulled. Never skip hooks with `--no-verify`.
- **GIT-9** Never commit secrets, `.env` files, build output or local tool state.
- **GIT-10** Coding agents commit, push or deploy only when a person asks in that conversation.

## Docs

- **DOC-1** Keep a `CHANGELOG.md`. Every piece of work gets an "Unreleased" entry in plain words: what changed and why.
- **DOC-2** When an API, data format or setting changes, update its doc in the same pull request.
- **DOC-3** Every new environment variable goes in `.env.example` with a one-line note, and in the setup doc.
- **DOC-4** Write down approved decisions where the team will find them (for example `docs/decisions/`).

## Writing (any text a person reads)

- **WRITE-1** Plain, warm and short. No em dashes, no hype words ("seamless", "unlock", "elevate"), no filler. Run it through the humanizer skill.
- **WRITE-2** Use the same word for the same thing everywhere.
- **WRITE-3** Users never see how the product works inside: no internal roles, pipelines, providers or tool names.

## Errors

- **ERR-1** Every error a person sees says what happened and what to do next, in one or two plain sentences. Never blame the person; avoid "invalid", "failed", "denied".
- **ERR-2** Never show raw errors: no stack traces, SQL, status codes, file paths, provider names or internal ids.
- **ERR-3** APIs return errors as `{ ok: false, error: "machine_code", message: "Plain sentence." }`.
- **ERR-4** Mask every error from a provider, API or the database at the boundary, and add a catch-all handler so nothing unhandled leaks.
- **ERR-5** Log the technical detail on the server as one JSON line with a request id. Log error names and codes only, never error messages: database errors repeat query values (emails, token hashes). Never log secrets, passwords, codes, tokens or message contents.
- **ERR-6** Sign-in and reset messages never reveal whether an account exists.

## Architecture and code

- **ARCH-1** Start as a modular monolith: one codebase, one deploy, modules split by business area, no circular dependencies. No microservices without approval.
- **ARCH-2** Business logic stays out of UI components and route handlers.
- **ARCH-3** Follow the existing patterns before adding a new one. No abstraction without a real use.
- **ARCH-4** Simple, readable code with names that explain intent. Small focused functions. No duplicated logic.
- **ARCH-5** Comments are rare: only for a security reason, a non-obvious constraint, or a workaround. Never narrate code, never leave commented-out code.
- **ARCH-6** No TODOs, placeholders or fake implementations in merged code.
- **ARCH-7** TypeScript stays strict. Never `any` or `@ts-ignore` to make something compile.
- **ARCH-8** Every AI call goes through one AI layer (one module), never a provider SDK called from anywhere else. Default provider order: Claude, then OpenAI, then Gemini.
- **ARCH-9** Code written by users or by AI only runs in a sandbox, never directly on a server.

## Dependencies and data

- **DEP-1** Never add or upgrade a dependency without approval. Prefer what the platform already gives.
- **DEP-2** Validate everything from outside: requests, webhooks, OAuth replies, files, AI replies.
- **DEP-3** Every database change is a migration committed with its code. Never edit an applied migration; add a new one. Add before you remove, never drop data without approval.
- **DEP-4** Production migrations are applied on purpose, only after the owner approves.

## Security

- **SEC-1** Secrets live in `.env` locally and in the host's secret settings in production. Never in code, logs, chat, issues or pull requests. If one leaks, rotate it and tell the owner.
- **SEC-2** **Never trust the frontend.** Prices, plans, scores, roles, permissions and where a payment returns to are decided on the server.
- **SEC-3** Deny by default: every API route needs sign-in unless it is on an explicit public list.
- **SEC-4** Check permissions on the server for every protected action. Expiring access is checked against the time of the request, not a flag a job removes later.
- **SEC-5** Sessions: short-lived signed access tokens (about 15 minutes), refresh tokens stored only as hashes and rotated on every use, a hard maximum session age, replay of an old refresh token ends the session. Cookies `HttpOnly`, `Secure`, explicit `SameSite`.
- **SEC-6** Passwords with Argon2id. One-time codes from a secure random source, stored hashed, checked and used in one atomic update.
- **SEC-7** Social sign-in never joins an existing account just because the email matches.
- **SEC-8** Deleting an account (and other destructive account actions: changing the login email, removing the owner) asks for the account password and checks it on the server. Never only a typed word like "DELETE" or a confirm button.
- **SEC-9** Staff accounts need two-factor, with recovery codes. Staff actions go to an append-only audit log. Nobody approves their own work.
- **SEC-10** Rate limit sign-in, sign-up, codes, resets and anything that sends email, per IP and per account, with counters shared across server instances (database), keys hashed. A stranger must not be able to lock someone out.
- **SEC-11** Every public POST has an origin check, a rate limit and a body size limit. Anything expensive a visitor can trigger also has a concurrency cap.
- **SEC-12** Redirects go through one allowlist helper. Email links come from the configured site URL, never from request headers.
- **SEC-13** Security headers: a strict Content Security Policy with no inline scripts, HSTS, `nosniff`, frame blocking, and `no-store` on API replies.
- **SEC-14** Webhooks: verify the signature, store each event once, match by the provider's ids (never by email).
- **SEC-15** Outside calls (payments, email, OAuth, AI) have timeouts. AI calls have input caps, output caps and daily spend limits.
- **SEC-16** The server refuses to start in production with missing or weak secrets. Live payment keys only work in production.
- **SEC-17** Every table that grows with traffic has a cleanup for expired rows.
- **SEC-18** Logout, password change and refresh-token reuse end the session's access tokens immediately (session id in the token, checked per request).
- **SEC-19** Browser sessions: access token in memory, refresh token in an `HttpOnly` cookie. Never `localStorage` or `sessionStorage`.
- **SEC-20** CLI and device sign-in use the device flow (RFC 8628): hashed device secret, short life, single use, approval only by someone allowed to mint the credential.
- **SEC-21** OAuth: `state` bound to the starting browser, PKCE, and the callback finished by the app, not shown raw.
- **SEC-22** Anything single-use (codes, invites, payments, credits) is claimed in one guarded `UPDATE ... WHERE status = ...` and has a race test.

## Speed

- **SPEED-1** Keep requests fast. Prefer zero extra database round trips: reuse what's already loaded, run independent reads at the same time, cache derived keys once, check cheap local things before the database.
- **SPEED-2** Measure new hot-path work (p50 and p95) and say the numbers.
- **SPEED-3** Slow non-essential work (emails, logging) runs after the response.

## UI and design

- **UI-1** One design system: its fonts, icons, colours and spacing. No generic, AI-looking layouts.
- **UI-2** Reuse components before creating new ones. Use design tokens, never one-off colours.
- **UI-3** Every screen works on phones and desktops with no sideways scrolling.
- **UI-4** Accessible: real buttons and labels, keyboard support, visible focus, enough contrast.
- **UI-5** No browser blue anywhere on websites: no blue tap flash on phones (`-webkit-tap-highlight-color: transparent`), no outline after a mouse click or tap (`:focus:not(:focus-visible) { outline: none }`), text selection and form controls in the brand colour (`::selection`, `accent-color`). Keyboard users keep a visible focus ring in the brand colour. Add a check script for it.
- **UI-6** Text never breaks in the middle of a word, a code name or a number.
- **UI-7** No browser validation popups (`noValidate`); show our own messages next to the field.
- **UI-8** One-time codes: one box per character, grouped, paste fills all, Backspace goes back.
- **UI-9** Short copy: never repeat what the page already shows.

## Testing and done

- **TEST-1** Every changed behaviour gets tests, including edge cases. A bug fix comes with a test that would have caught it.
- **TEST-2** Every guard is proven: remove it on purpose, watch a test fail, put it back.
- **TEST-3** Before saying it works, run it for real (server, binary, browser) and say what was not checked.
- **TEST-4** Before asking for review: type check, lint/code rules, all tests (against a real throwaway database when the database is touched) and the build. Say in the pull request what ran.
- **TEST-5** Check UI changes in a real browser at phone and desktop widths.
- **TEST-6** Tests never call real AI providers, send real emails or touch production data.
- **TEST-7** New projects get: git hooks that enforce the branch, commit and no-AI-author rules; a check script (types, secrets, banned patterns); and CI that runs all of it on every pull request.

**Done means:** it follows these rules, fits the architecture, all checks and CI pass, the changelog and docs are updated, and nothing unrelated is in the change.
