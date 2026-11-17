<!--
Copyright 2026 TomTom International BV.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
-->

# `sdk-migration-summary.md` schema

Written once, at step 8, only when something was actually applied — the
reference-only path in step 6 never produces this file. Self-contained,
and survives a rollback (step 9's `git clean -fd -e
sdk-migration-summary.md`). Same citation discipline as the plan: every
"Reason (quoted)" line an actual substring of its source, never a
paraphrase.

The skill itself never builds or tests the project — only the integrator
knows the correct build variant/flavor for their setup, so this file has
no build/test field. (A test harness validating the skill against a fixed
fixture is a different situation — see the note at the end of this file.)

## Frontmatter

```yaml
---
source_version: "2.1.2"
target_version: "2.5.0"
versions_migrated: ["2.2", "2.3", "2.4", "2.5"]
decision: pending
rollback_sha: "987e4ba..."
generated_at: "2026-08-06T09:26:00Z"
---
```

`versions_migrated` is copied from the plan's `versions_processed` once
accumulation is complete — every version that was actually read, not just
planned. `decision` starts as `pending` and is the one field step 9
updates in place (`keep` or `rolled_back`) — everything else in this file
is written once and never revisited.

## Body

```markdown
# NavSDK migration summary: 2.1.2 → 2.5.0

## Versions migrated
2.2, 2.3, 2.4, 2.5

## Changes applied

### [Breaking] Traffic sign/light visualization now disabled by default (Version 2.4)
- **Reason (quoted)**: "Traffic sign and traffic light visualization in
  `...NavigationVisualization` is now disabled by default."
- **Files changed**: none — behavior accepted as-is, no code edit required
  (see plan for the full affected-files list)

### [Deprecation] `...maps.visualization:navigation` module relocated (Version 2.4)
- **Reason (quoted)**: "The contents of the `...maps.visualization:navigation`
  module have been relocated to `...maps.visualization:visualization`."
- **Files changed**: `gradle/libs.versions.toml:66`

## Left for manual attention

- `buildSdkConfiguration` deprecation (Version 2.4) — uncertain confidence,
  no full before/after signature found in any source.

## Decision

pending
```

The "Changes applied" section lists only what actually got edited (or
explicitly accepted as a no-code-change behavior change) — not the
discarded/not-applicable items from the plan. "Left for manual attention"
carries forward anything `skipped-by-integrator`, any `uncertain`-
confidence entry, any `deprecation`-category entry with no replacement
named (SKILL.md step 4a), and any entry with `Status: pending` whose
stated precondition wasn't found in the project (SKILL.md step 4c).

Step 9 updates only the frontmatter's `decision` field and the closing
`## Decision` section (`keep (uncommitted)` or `rolled back to
<rollback_sha>`) — everything above that is finalized at step 8 and never
changes again.

**Note for test harnesses only.** Something validating the skill against
a fixed fixture (not a real integrator) may need a build/test result to
judge a run. If so, append it as its own clearly separate section (e.g.
`## [Testing only] Build verification — not part of the skill's output`)
after this file is written, never inside the sections above — this file's
own schema has no build/test field, and nothing here should read as if
the skill produced one.
