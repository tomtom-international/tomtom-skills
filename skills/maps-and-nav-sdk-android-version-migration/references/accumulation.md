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

# Accumulation (SKILL.md step 4)

Read this when SKILL.md step 4 says to process a version: run 4a–4d, in
order, to build that version's `## Version <version>` plan entry.

## Contents

- [4a. Fetch this version's sources](#4a-fetch-this-versions-sources)
- [4b. Resolve an unnamed replacement](#4b-resolve-an-unnamed-replacement)
- [4c. Filter to what the project uses](#4c-filter-to-what-the-project-uses)
- [4d. Write the checkpoint](#4d-write-the-checkpoint)

#### 4a. Fetch this version's sources

Run `scripts/resolve-version-step.sh "<source_version>" "<target_version>"
"<this_minor_line>" "<previous_version|none>"` to determine the step type
and patch bounds. For the first step in the run, pass `none` as
`<previous_version>`; otherwise pass the version processed in the previous
iteration. The script outputs three lines: `step_type=minor|major`,
`min_patch=N|none`, and `max_patch=N|none`.

Look up this version's release-note URL in the cached `llms.txt`, fetch it
with `scripts/fetch-doc.sh` (same as any other fetch), then filter it with
`scripts/select-release-subsections.sh "<release-note cache path>"
"<min-patch>" "<max-patch>"` using the bounds the script printed. This
gets only the `# Version X.Y.Z` subsections relevant to this step.

If `step_type=major`, additionally look in the same cached `llms.txt`
for any entry whose URL contains `migrate-to-sdk-v<major>` (the major
number being the *new* one) — the migration guide's URL slug; production's
index isn't partitioned by section, so don't scope this to a heading. If
found, fetch and `Read` it too
and treat it as a primary source alongside the release note: the
migration guide provides before/after code patterns organized by
functional category (module restructuring, package renames, permission
updates, ...); the release note provides the rationale behind each
change. If no such entry exists in `llms.txt`, proceed with the release
note alone and say so plainly in this version's plan section ("no
migration guide available for this major version — coverage may be
reduced").

Either way, extract every breaking change, deprecation, new feature, and
improvement, each with its stated reason. Quote the source exactly — never
paraphrase what goes in a plan entry's "Reason (quoted)" field (see
`references/migration-plan-schema.md`). When both a migration guide and a
release note describe the same change, cite the migration guide for the
before/after pattern and the release note for the rationale, rather than
picking just one.

A change with a full before/after signature given directly in its
source gets `Confidence: matched` — the default for every entry unless
one of the cases below applies.

A change with **no actionable edit** — the release note states a
behavior/config change directly, with no symbol rename or signature
involved — also gets `Confidence: matched`; its `Suggested change`
states no code edit is required, just that the new behavior is accepted
as-is.

**Precondition.** If the source states the suggested change only works
given something else already being true in the project (e.g. "requires
`TomTomSdk.initialize(...)` to have already been called," "only
available once X is configured"), record that precondition alongside
the change — quoted, same as the change's own reason. Don't infer a
precondition that isn't stated; this only applies when the source names
one explicitly. Checked against the project in 4c.

A `deprecation`-category change with a replacement named in the same
release note is applied like any other change (step 7). Without a named
replacement, it's recorded for awareness only (`Status: noted`, no edit)
— until the same symbol shows up later as a removal (step 4b).

#### 4b. Resolve an unnamed replacement

A change described without a full before/after signature (a renamed
method, an added/reordered parameter, a changed return type, a
restructured class): fetch `<api_reference_base>/<X.Y.Z>/scripts/pages.json`,
where `<X.Y.Z>` is the `# Version X.Y.Z` heading this change was extracted
from in 4a (same cache mechanism as any other fetch), then run
`scripts/resolve-api-member.sh "<pages.json cache path>" "<FQN>"`.

- Exit 2 → no match: mark it `uncertain`.
- Exit 0 → one match: its printed line is the real current declaration
  (full parameter list for a function/constructor, plain type for a
  property). Quote it as `Suggested change`, `Confidence:
  api-reference`, cited to the API-reference page instead of the
  release note.
- Exit 3 → multiple matches (an overload set): mark it `uncertain`, same
  as no match. An argument count alone can't tell overloads apart (two
  overloads can take the same number of arguments and differ only in a
  parameter's type, e.g. one defaulted trailing parameter swapped for
  another), so don't try to guess which one applies. List each printed
  candidate signature in the version section's entry, so the integrator
  can pick the right one themselves.

A **removal** with **no replacement named** in this same release note —
try each in order, stopping at the first hit:
1. An earlier version already processed in this run resolved the same
   symbol via its own deprecation entry (4a) with a named replacement
   (already `Status: pending`) → reuse it directly, appending this
   version's citation to its existing `Reason (quoted)` rather than
   creating a new entry.
2. The migration guide's before/after catalog has a category match,
   even if the exact symbol isn't named → use that. If an earlier
   `noted` entry already exists for this symbol, update it in place
   (`Status`: `noted` → `pending`); otherwise write a new entry
   (`Status: pending`).
3. Neither → mark it `uncertain` as a new, separate entry — leave any
   earlier `noted` entry for this symbol untouched, since no
   replacement was resolved. Don't fetch any further doc page
   (getting-started guides, API-reference pages, or anything else)
   looking for one.

A **Gradle dependency-coordinate rename** specifically — a docs-listed
"old" artifact name won't always match the project's actual coordinate
character-for-character (e.g. missing a redundant prefix segment, or
carrying an extra platform suffix like `-android`). Before concluding "no
match, discard," check for this kind of near-match — same artifact name
modulo a leading/trailing segment — not just an exact string match.

**Chained renames.** A later version's "old" coordinate can match an
earlier-processed version's own rename target in this run, not just the
project's pre-migration source — check the plan file's already-written
entries for this before grepping the project directly. If found, update
that same entry's target coordinate and status instead of creating a
second, competing entry, appending this version's citation to the
existing `Reason (quoted)` rather than replacing it. Only grep the project's
original source if no such prior entry exists.

If a migration guide and a release note **disagree** on the replacement
name for the same source coordinate, check this once, after every
version through `target_version` has been processed (not per-version):
1. Extract the literal version from that coordinate's "Version 2"
   example in the guide.
2. `target_version` >= that version → prefer the guide's name:
   `Confidence: guide-fallback`, its `Suggested change` cited to the
   guide instead of the release note (`Reason (quoted)` still quotes the
   release note).
3. `target_version` < that version → keep the chain's name, no flag.
4. Can't extract a version, or neither case applies → mark the entry
   `uncertain`, quoting both candidate names.

Either way, `Edit` the entry's `Confidence`/`Reason (quoted)`/`Suggested
change` fields in `sdk-migration-plan.md` to reflect the outcome.

(`map-display`/`map-display-compose` has its own dedicated resolution
instead — see `map_display_variant` in 4c below.)

#### 4c. Filter to what the project uses

**Relevance filter.** For each extracted change, `Grep` the project
root for whatever it names — Kotlin/Java symbol, permission string,
Gradle dependency coordinate. Not found → discard. Found → check the
match is a real usage, not a coincidental substring hit (e.g. a common
word fragment inside an unrelated identifier), before treating it as
relevant. Disregard any match inside `sdk-migration-plan.md`,
`sdk-migration-summary.md`, or `.navsdk-migration-cache/` — the skill's
own generated files, not integrator code.

Search terms are regex, not literal — escape parens/brackets if the term
has them; a bare dot (as in `com.tomtom.sdk`) is fine to leave unescaped.
Prefer the bare symbol/class name over a fully-qualified path (a
wildcard-imported usage won't contain the full path anywhere), and for a
Gradle coordinate, search the group and artifact name as **separate**
terms — version catalogs routinely split them across fields rather than
one combined `group:artifact` string.

Tier-restriction changes (`complete`/`extended`) only apply to NavSDK
2.0+; skip below that. Resolve the tier once and write it to the plan
file's `navsdk_tier` field so a resumed session doesn't ask again:
1. If the plan file already has `navsdk_tier` set, use that.
2. Else if `source_version` is 2.x+, `Grep` for
   `missingDimensionStrategy("tomtom-sdk-version"`. Found → `Edit` that
   value into `navsdk_tier`.
3. Else, or if 2.x+ with no match found, default to `complete` — the
   tier for standard use cases — and
   `Edit` it into `navsdk_tier` directly, no need to ask (`extended` only
   applies to a specific unmet need and requires contacting TomTom Sales;
   it's not a default to offer).

**Casing.** The release note's own prose capitalizes these as
`Complete`/`Extended` — plain English words in a sentence. The actual
Gradle flavor value is lowercase (`complete`/`extended`) and must be
written that way in the `missingDimensionStrategy(...)` call. When
writing this entry's `Suggested change` and the real code edit (step
7), use `navsdk_tier`'s own resolved value directly — never copy the
release note's capitalization.

Reuse `navsdk_tier` for every tier-restriction change for the rest of the
run, including when applying a 1.x→2.x major step's own
`missingDimensionStrategy` addition in step 7.

**Map display variant (`standard`/`premium`)**, only if the project
uses `map-display`/`map-display-compose` — no version gate, these
coordinates predate 2.0 too. Independent of `navsdk_tier` — don't infer
one from the other. Resolve once into the plan file's
`map_display_variant` field:
1. Already set in the plan file → use that.
2. Else check the project's existing map-display dependency name:
   - contains `standard` (e.g. `map-display-standard`,
     `map-display-compose-standard`) → `standard`
   - contains `premium` (e.g. `map-display-premium`,
     `map-display-compose-premium`) → `premium`
3. Else default to `premium` — the current default map display — and
   `Edit` it into `map_display_variant` directly, no need to ask.

Reuse it for every `map-display`/`map-display-compose` rename in the run.

**Project-wide build requirements (`compileSdk`, Android Gradle Plugin
version).** Treat these as always relevant even with no grep target —
write them into the plan as a normal entry (same shape as any other
change, per `references/migration-plan-schema.md`).

**No-actionable-edit entries with no named symbol** (4a). Treat these
as always relevant even with no grep target — the behavior applies
regardless of what the project uses. One that does name a symbol still
goes through the relevance filter as usual.

**Precondition check.** For a change that recorded a precondition (4a),
`Grep` the project for it too, same as the change's own symbol. Found →
nothing changes, continue as normal. Not found → keep `Confidence:
matched` (the suggested change itself is still correctly known) but
don't apply it automatically in step 7 — list it in `## Needs your
review` (step 5) instead, naming the missing precondition.

#### 4d. Write the checkpoint

*Why: this write is what lets a resumed session (e.g. after a context
compaction) pick up from `versions_processed` instead of starting over.*

`Read` the current `sdk-migration-plan.md`, then `Write` it back with:
- a `## Version <version>` section appended to the body (or replacing an
  existing one of the same version, if resuming after a partial attempt),
  following the per-version shape in `references/migration-plan-schema.md`
  (category, quoted reason, affected files/lines, confidence, status) for
  every change that survived the relevance filter — `Status: pending`
  unless it's a no-replacement deprecation (`noted`, per 4a);
- the frontmatter's `versions_processed` with this version appended, and
  `updated_at` refreshed.

Do this for every version **before** starting the next one.

