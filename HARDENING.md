<!-- markdownlint-disable -->

# Hardening Report: goptics--vizb/v0.23.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **goptics--vizb/v0.23.1** was hardened automatically. 5 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

action.yml has a composite step that uses a mutable tag instead of a full commit SHA: `uses: actions/cache@v6`. Pin it to the 40-character commit SHA, with the tag in a comment.

Locations:

- `action.yml:153`

### github-env-injection (severity: high)

The 'Add vizb to PATH' step runs `echo "$HOME/.local/bin" >> "$GITHUB_PATH"`. HOME is a process env var that the composite action inherits and does not set itself, so the calling workflow can control it. It is written to $GITHUB_PATH without first passing through `printf '%s' ... | tr -d '\n\r'`, so a newline in the value would add extra PATH entries.

Locations:

- `action.yml:169`

### github-env-injection (severity: high)

The supporting script action/resolve.sh (run by the 'Resolve vizb version' step) copies the inherited env var GITHUB_ACTION_REF into TAG (`TAG="$REF"`). It then writes `echo "tag=$TAG" >> "$GITHUB_OUTPUT"` without the `printf '%s' ... | tr -d '\n\r'` step. This is case (e): an inherited env var forwarded to a special file without stripping newlines.

Locations:

- `action/resolve.sh:19`
- `action.yml:146`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action/resolve.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/action/resolve.sh b/action/resolve.sh
index 2fb5a77..df334aa 100644
--- a/action/resolve.sh
+++ b/action/resolve.sh
@@ -16,4 +16,5 @@ else
   TAG="$REF"
 fi
 
-echo "tag=$TAG" >> "$GITHUB_OUTPUT"
+SAFE_TAG=$(printf '%s' "$TAG" | tr -d '\n\r')
+echo "tag=$SAFE_TAG" >> "$GITHUB_OUTPUT"

```

Locations:

- `action/resolve.sh`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/action.yml b/action.yml
index dd23918..95d101e 100644
--- a/action.yml
+++ b/action.yml
@@ -160,7 +160,9 @@ runs:
 
     - name: Add vizb to PATH
       shell: bash
-      run: echo "$HOME/.local/bin" >> "$GITHUB_PATH"
+      run: |
+        safe=$(printf '%s' "$HOME/.local/bin" | tr -d '\n\r')
+        echo "$safe" >> "$GITHUB_PATH"
 
     - name: Run vizb pipeline
       shell: bash

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, github-env-injection, prior-fix

**Notes:**

Pinned actions/cache@v6 to 55cc8345863c7cc4c66a329aec7e433d2d1c52a9. 'Add vizb to PATH' now strips newlines from $HOME/.local/bin before writing to $GITHUB_PATH. resolve.sh strips newlines from TAG before writing to $GITHUB_OUTPUT. Also resolve.sh took the mirror's GITHUB_ACTION_REF, which install.sh then uses as the release tag for a download from goptics/vizb. I replaced it with the upstream_ref literal v0.23.1 so the download targets a real upstream release.

