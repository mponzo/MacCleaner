# Release artifacts

`version.json` is the in-repo update manifest (version, notes, `zip_url` / `dmg_url`, `zip_sha256`).

**Binary packages (`.dmg`, `.zip`, CLI `.tar.gz`) are not tracked in git.** Packaging scripts still write them under this directory locally; upload the resulting assets to [GitHub Releases](https://github.com/mponzo/MacCleaner/releases). Cask, formula, site download links, and in-app updates all point at Release download URLs — not at files in this tree.

After `./Scripts/package-app.sh` (or `sign-and-notarize.sh` / `package-cli.sh`), publish with something like:

```bash
gh release upload "v${VERSION}" \
  "releases/MacCleaner-${VERSION}.dmg" \
  "releases/MacCleaner-${VERSION}.zip" \
  --clobber
```

Keep `version.json` (and Homebrew `Casks/` / `Formula/` shas) in sync with the uploaded assets.
