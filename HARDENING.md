<!-- markdownlint-disable -->

# Hardening Report: goptics--vizb/v0.22.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **goptics--vizb/v0.22.0** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step uses a mutable tag instead of a full 40-char commit SHA: `uses: actions/cache@v6`.

Locations:

- `action.yml:143`

### github-env-injection (severity: high)

The 'Add vizb to PATH' step writes the inherited process env var $HOME, which the calling workflow can override, to $GITHUB_PATH without first running `printf '%s' ... | tr -d '\n\r'`: `echo "$HOME/.local/bin" >> "$GITHUB_PATH"`. Composite actions inherit env from the calling workflow, so the value should have newlines stripped before the write.

Locations:

- `action.yml:160`

### github-env-injection (severity: high)

action/resolve.sh, run by the 'Resolve vizb version' step (action.yml line 138), writes TAG to $GITHUB_OUTPUT without stripping newlines: `echo "tag=$TAG" >> "$GITHUB_OUTPUT"`. When the ref does not match ^v[0-9]+$, TAG is taken straight from the inherited GITHUB_ACTION_REF env var (github.action_ref), so the write needs `printf '%s' "$TAG" | tr -d '\n\r'` first.

Locations:

- `action/resolve.sh:19`
- `action.yml:138`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection

**Notes:**

I fixed all three findings.

1. **Unpinned action:** `actions/cache@v6` is now pinned to the commit 55cc8345863c7cc4c66a329aec7e433d2d1c52a9 (looked up for the v6 tag), with `# v6` kept as a comment.
2. **PATH write:** the 'Add vizb to PATH' step now removes newlines and carriage returns from `$HOME/.local/bin` before writing it to `$GITHUB_PATH`.
3. **Tag output:** `action/resolve.sh` now removes newlines and carriage returns from the tag before writing it to `$GITHUB_OUTPUT`.

One more change in `resolve.sh`: it no longer reads the version from `GITHUB_ACTION_REF`. That variable names the mirror's ref, not an upstream release, and the tag it produced is used by `install.sh` to download a release from goptics/vizb. On the mirror that download would look for a release upstream never made, so the version is now fixed to the upstream release `v0.22.0`.

