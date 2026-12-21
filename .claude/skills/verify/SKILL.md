---
name: verify
description: Verify a change to this plugin from a fresh clone, headless, without Obsidian, a vault or a Google Drive account. Use before you say a change works or open a pull request.
---

# Verify a change

Nothing here needs Obsidian, a vault, Google credentials or a `.env` file. The tests mock the `obsidian` module and every Drive and OAuth request, so they run offline.

From the repository root:

```bash
npm ci
scripts/check.sh
```

`npm ci` needs network access to registry.npmjs.org. `check.sh` does not.

## What passing looks like

- `check.sh` exits 0 and its last line is `check.sh: all checks passed`.
- ESLint reports 0 errors. Two existing `obsidianmd/hardcoded-config-path` warnings in `tests/pull.test.ts` are known and do not fail the check.
- Vitest prints `Test Files  N passed` with no failures.
- The build prints `.env not found. Continuing without it.` That is expected: without `.env` the bundle has empty OAuth defaults, as in a public release.
- `main.js` appears at the repository root. It is git-ignored; do not commit it.

## When a change touches sync or auth

Add or extend a test in `tests/` next to the helper you changed, following the existing `vi.mock('obsidian', ...)` setup. A real end-to-end run needs the owner's Google Cloud client and a device, so say in the pull request that it was not done instead of trying it.
