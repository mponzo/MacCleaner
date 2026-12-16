# Security Policy

## Supported versions

Security fixes are applied on the latest MacCleaner release on the `main` branch and the corresponding GitHub Release assets. Older point releases may not receive backports.

## Reporting a vulnerability

Please **do not** open a public GitHub issue for security reports.

Prefer one of:

1. [GitHub private vulnerability reporting](https://github.com/mponzo/MacCleaner/security/advisories/new) for this repository (preferred when available).
2. Email the maintainer via the address on the [GitHub profile](https://github.com/mponzo) with a clear subject such as `MacCleaner security report`.

Include enough detail to reproduce (affected version, OS, steps, impact). We will acknowledge reports and coordinate disclosure for confirmed issues.

## Scope notes

- The marketing site is a static GitHub Pages export; prefer reports that affect downloaders, update trust, signing/notarization, or privileged cleanup paths.
- Do not include secrets in public PRs. Notarization credentials (`.env.notarize`, `AuthKey_*.p8`) must stay local and gitignored.
