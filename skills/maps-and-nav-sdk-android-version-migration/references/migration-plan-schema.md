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

# `sdk-migration-plan.md` schema

Written to the integrator project's root directory. Serves two roles,
both before/during application:

1. **Durable resume checkpoint** (SKILL.md step 4d) — the frontmatter's
   `status` and `versions_processed` tell a resumed session exactly
   what's left to do.
2. **Human-facing plan for review** (SKILL.md steps 5 and 6) — the body
   is what gets presented to the integrator ahead of the
   apply/skip/reference decision.

Once something is actually applied, `sdk-migration-summary.md` (see
`references/migration-summary-schema.md`) takes over as the durable
record — this file is disposable after that point (SKILL.md step 9).

## Contents

- [Frontmatter](#frontmatter)
- [Body](#body)
- [Major-step sections](#major-step-sections)

## Frontmatter

The agent creates and updates this file directly with `Write`/`Edit`, per
SKILL.md steps 3, 4d, 5, 6, 7, and 8.

```yaml
---
schema_version: 1
source_version: "2.3.0"
target_version: "2.4.2"
docs_base_url: "https://docs.tomtom.com"
rollback_sha: "abc123..."
status: accumulating
navsdk_tier: null
map_display_variant: null
versions_planned: ["2.4"]
versions_processed: ["2.4"]
generated_at: "2026-08-05T18:50:00Z"
updated_at: "2026-08-05T19:10:00Z"
---
```

`status` values: `accumulating` → `ready_for_review` → `applying` →
`applied` → `verified`.

`versions_planned` is set once, right after step 3 (discovery), and never
changes — the full ordered list of minor-line versions to process (see
SKILL.md step 3). `versions_processed` grows one entry at a time as step
4 completes each version; comparing the two is how a resumed session
knows where to pick up. Major-boundary steps aren't flagged here —
derived inline during step 4 from each version's leading digit.

`navsdk_tier` starts `null` and is set at most once, the first time a
tier-restriction change comes up (step 4c) — either from the project's
`missingDimensionStrategy("tomtom-sdk-version", ...)` config, or
defaulted to `complete` when that config doesn't exist yet (never asked,
never added to `## Needs your review`).

`map_display_variant` starts `null` and is set at most once, resolved
independently (step 4c) — its own dependency-name check, defaulting to
`premium` when it doesn't match, same as `navsdk_tier` — independent
field, independent value.

## Body

Starts with a `## Needs your review` section (added at SKILL.md step 5,
once accumulation finishes), then one `##` section per processed version,
in the order they were accumulated — matches `versions_processed` order,
since step 4's loop is strictly sequential.

```markdown
## Needs your review

- [Uncertain] Version 2.4 — `NavigationConfiguration.Builder no longer
  accepts xyz()` — no full before/after signature found in any source.
- [Guide-fallback] Version 2.1 — `map-data-store-online` renamed —
  release-note chain didn't reach the same name as the migration guide;
  guide's name used instead.
```

One line per `uncertain`/`guide-fallback` change across all versions —
same wording as that entry's heading, no need to repeat its full detail
here.

```markdown
## Version 2.4

Source: https://docs.tomtom.com/navigation/android/releases/versions/2.4.md
Fetched at: 2026-08-05T18:52:00Z

### [Breaking] NavigationConfiguration.Builder no longer accepts `xyz()`

- **Category**: breaking-change | deprecation | new-feature | improvement
- **Reason (quoted)**: "> exact sentence copied from the release note"
- **Affected in your project**:
  - `app/src/main/java/.../NavigationSetup.kt:42` — calls `.xyz(...)`
- **Suggested change**: <short actionable note from the source itself; if
  the release note didn't include a full before/after signature, mark
  `uncertain` instead — see SKILL.md step 4b. An overload set that
  `scripts/resolve-api-member.sh` couldn't narrow to one candidate is
  also `uncertain`: list each candidate signature here instead of
  picking one>
- **Confidence**: matched | uncertain | guide-fallback | api-reference
- **Status**: pending | applied | skipped-by-integrator | noted
```

`noted` (a `deprecation` with no named replacement, SKILL.md step 4a) —
no edit, ever, unless a later removal resolves a replacement (step 4b),
which updates it to `pending`.

A removal (SKILL.md step 4b) files as `Category: breaking-change`.

A change with **no traceable source quote** must not appear in the plan
as if it were confidently sourced — mark it `uncertain`. Every entry's
`Reason (quoted)` line must be an actual substring of the fetched release
note or migration guide — never a paraphrase.

A **`guide-fallback`** entry (SKILL.md step 4b) re-cites only
`Suggested change` to the guide; `Reason (quoted)` still quotes the
release-note chain:

- **Reason (quoted)**: "> exact release-note sentence from the chain"
- **Suggested change**: "> exact guide sentence/example naming the
  replacement"
- **Confidence**: guide-fallback

An **`api-reference`** entry (SKILL.md step 4b) cites the API-reference
page instead of a release note:

- **Reason (quoted)**: "> exact release-note sentence describing the
  change, without a full signature"
- **Suggested change**: "> the symbol's `name` field from
  `scripts/pages.json` — its real current signature"
- **Confidence**: api-reference

A `matched` entry whose source states a **precondition** (SKILL.md step
4a/4c — e.g. "requires `TomTomSdk.initialize(...)` to have already been
called") adds one field:

- **Precondition (quoted)**: "> exact source sentence naming the
  prerequisite"
- **Precondition found in project**: yes | no

`no` keeps `Confidence: matched` but excludes the entry from step 7's
automatic apply (treated like `uncertain` for that purpose only) and
adds it to `## Needs your review` (step 5) — it stays `Status: pending`
for the integrator to apply by hand once they've confirmed the
precondition themselves.

A tier-restriction change (`complete`/`extended`, NavSDK 2.0+ only) uses
this exact same shape — no special category. Its confidence is always
`matched`: tier resolution (SKILL.md step 4c) is either a fixed grep
check or a deliberate default (`complete`), never a guess — and always
written lowercase in the actual Gradle line, regardless of how the
release note capitalizes it in prose — note which of the two it was in
"Affected in your project."

A project-wide build requirement (`compileSdk`, Android Gradle Plugin
version) also uses this exact same shape, `Category: breaking-change`.
Its "Affected in your project" line names the project-wide config
location (e.g. `app/build.gradle.kts:12 — compileSdk`) instead of a grep
match.

### Major-step sections

A major step (one where this version's leading digit differs from the
previous version processed — see SKILL.md step 4a) uses the same
per-change entry shape, but its section header adds a second `Source:`
line when a migration guide was found, and a callout when one wasn't:

```markdown
## Version 2.1 (major: 1 -> 2)

Source (release notes): https://docs.tomtom.com/navigation/android/releases/versions/2.1.md
Source (migration guide): https://docs.tomtom.com/navigation/android/getting-started/migrate-to-sdk-v2/step-by-step-guide.md
Fetched at: 2026-08-06T10:00:00Z

### [Breaking] ...
- **Reason (quoted)**: "<rationale, quoted from the release note>"
- **Before/after pattern (quoted from migration guide)**: "<snippet>"
...
```

If no migration guide was published for that major version, omit the
"Source (migration guide)" line and add instead:

```markdown
> **No migration guide available for this major version.** Proceeding on
> release notes only — coverage of structural/breaking changes may be
> reduced. This is expected, not an error.
```
