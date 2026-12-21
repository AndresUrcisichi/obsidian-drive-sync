# GDrive Vault Sync

An Obsidian plugin that syncs a vault through the user's own Google Drive, on desktop and iOS. `main.ts` holds the plugin class; the sync and auth logic lives in `helpers/`, with tests in `tests/`.

## Check

Run `npm ci` once, then `scripts/check.sh`. It runs ESLint, Vitest and the production build, which includes `tsc -noEmit`. The Stop hook runs it when the tree has changes, and the Check workflow runs it on every pull request. The `verify` skill says what a passing run looks like.

## Constraints the code does not explain

- The plugin runs on iPhone (`isDesktopOnly` is false), where Node and Electron modules do not exist. Keep them out of top-level imports. The one Electron call, in `helpers/auth.ts`, is a runtime `require` behind `Platform.isDesktopApp`.
- Send HTTP through Obsidian's `requestUrl`, via `helpers/requests.ts`, not `fetch`. `requestUrl` is not bound by browser CORS rules, and the wrapper adds retries with backoff and token refresh.
- The OAuth scope is `drive.file`, so the plugin only sees files it created itself. Code cannot rely on finding files a person uploaded to Drive by hand.
- The client secret and refresh token live in `app.secretStorage`, never in the settings saved to `data.json`. `data.json` is plain text in the vault folder, and the plugin this one forks uploaded it to Drive with the token inside. `isPrivatePluginFile` in `helpers/drive.ts` also keeps this plugin's `data.json` off Drive, and keeps a `main.js` with a baked-in secret off Drive too.
- Public releases never include the client secret. `release.yml` passes only `GDVS_CLIENT_ID` and `GDVS_REDIRECT_URI`; do not add the secret to any workflow.
- Drive files are tagged with the vault name (`properties.vault`), which is how each device finds its vault. Changing that key, or how remote changes are detected (only the Drive changes feed, never timestamps against the local clock), breaks existing installs.
- Deletes move files to the Drive trash rather than erasing them, so users can recover them for 30 days. Uploads use IDs reserved with `generateIds`, so a retried upload cannot create a duplicate. Keep both properties.
- Command IDs (`sign-in`, `push`, `pull`, `reset`, `fix-drive-path`) are public: users bind hotkeys to them. Do not rename them.
- The `obsidian` npm package ships only type definitions, so every test mocks it with `vi.mock('obsidian', ...)`.

## Releases

The owner releases. Pushing a tag runs `release.yml`, which publishes `main.js`, `manifest.json` and `styles.css` to a GitHub release, and BRAT installs from there on iPhone. Tags match the manifest version with no `v` prefix (see `.npmrc`). Do not create tags or releases, and do not commit `main.js`.

## Conventions

Code, UI strings, commits and pull requests are in English. The README is in Spanish.

## Working in this repo with Claude Code

`.claude/settings.json` denies reads of `.env*` files, so sandboxed commands see `.env.example` as empty and `git status` lists it as modified. Stage files by name and never commit that change. The Stop hook runs outside the sandbox, so it is not affected.
