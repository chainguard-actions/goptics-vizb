<!-- markdownlint-disable -->

# Hardening Report: goptics--vizb/v0.23.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **goptics--vizb/v0.23.0** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml composite step uses a mutable tag rather than a full 40-char commit SHA: `uses: actions/cache@v6`. Pin to a commit SHA (e.g. actions/cache@<sha> # v6).

Locations:

- `action.yml:157`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses

**Notes:**

Pinned actions/cache@v6 to 55cc8345863c7cc4c66a329aec7e433d2d1c52a9 (# v6) in action.yml.

