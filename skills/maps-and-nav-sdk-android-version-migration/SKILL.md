---
name: maps-and-nav-sdk-android-version-migration
description: Use when asked to upgrade, bump, or migrate the NavSDK or TomTom Maps and Navigation SDK dependency in an Android project. Migrates the project between NavSDK versions, including across major-version boundaries, with every change traced to an exact quoted source and nothing applied without integrator approval. Does not build or run tests; verification stays with the integrator.
allowed-tools: Read, Edit, Write, Grep, Bash, AskUserQuestion
license: Complete terms in LICENSE
metadata:
  last-updated: '2026-11-23'
---

# TomTom Maps and Navigation SDK for Android – Version Migration Skill

## General instructions for all Maps and Navigation SDK skills

### Check developer portal access

Before any version check or implementation step, verify that the TomTom developer portal is reachable. The portal index, `llms.txt`, is large, so run the following command to fetch it and keep only the Maps and Navigation SDK for Android pages instead of reading it whole:

    curl -sfL https://docs.tomtom.com/llms.txt | grep 'navigation/android'

- If the command prints a list of links, the portal is reachable. Continue with the remaining checks.
- If the command fails or prints nothing, inform the user and recommend the following actions:
  - Verify network connectivity and access to the developer portal.
  - Check whether a VPN, firewall, proxy, or environment permissions restrict access.
  - If access cannot be restored, ask the user to provide the contents of the documentation pages this skill references, by opening the links and copying the content.

### Verify the NavSDK version

This skill was published for NavSDK **2.7.2**, and the online guides it points to describe that version.

1. Determine which NavSDK version the project uses: check the `com.tomtom.sdk` dependency versions in the Gradle version catalog (`gradle/libs.versions.toml`) or in the module build files.
2. If the project uses a version older than 2.7.2, tell the user that the project uses an outdated NavSDK version and that guidance from the online guides may not match the project's APIs or compile against them. Recommend upgrading to 2.7.2 with the `maps-and-nav-sdk-android-version-migration` skill.
3. If the project uses a version newer than 2.7.2, tell the user that the installed skills are outdated and that they should install the skills published for their NavSDK release.

Do not mix guidance across versions without telling the user.

### Use only GA APIs

Use only generally available (GA) APIs of the `complete` SDK flavor. The [API lifecycle policy](https://docs.tomtom.com/navigation/android/api-reference/api-lifecycle.md) explains the API maturity statuses and how to recognize them. To check the flavor, look for a line like `missingDimensionStrategy("tomtom-sdk-version", "complete")` in the Android Gradle configuration files.

If the task cannot be completed with GA APIs of the `complete` flavor, tell the user which part of the task needs another API and why. Do not write code that uses a non-GA API or an API outside the `complete` flavor unless the user explicitly asks for it.

#### Deprecated APIs

**If an API is deprecated**, do not use it. Use the replacement that its deprecation names, in the `ReplaceWith` argument of the `@Deprecated` annotation or in the deprecation message, when there is one. If there is no replacement, warn the user, quote the removal note from its documentation, and get explicit confirmation before writing any code that uses the deprecated API. Deprecation may surface as a `@Deprecated` annotation (for example `@Deprecated("This will be removed from future releases after <Date>", level = DeprecationLevel.WARNING)`), as a Kotlin compiler warning during the build, or as a note in the online guides.

### Imports

A code sample may be followed by a link to the file in the TomTom example app
that it was taken from. To get the sample's imports, fetch only that file and keep
its NavSDK import lines. Replace `<link>` with the GitHub link that follows the sample:

    curl -sfL "$(echo '<link>' | sed -e 's|://github\.com/|://raw.githubusercontent.com/|' -e 's|/blob/|/|' -e 's|#.*||')" | grep '^import com\.tomtom\.sdk'

If the command prints nothing, the link is wrong or the file has moved. Look up the
symbols in the API reference search index instead. Do not clone or browse the repository.

If a symbol has no link and no linked file, look it up in the API reference search
index for NavSDK 2.7.2. The `description` field is the fully qualified name,
which is the import:

    curl -s https://developer.tomtom.com/assets/downloads/tomtom-sdks/android/api-reference/2.7.2/scripts/pages.json | grep -oE '"description":"com\.tomtom\.sdk[^"]*\.<Symbol>"' | sort -u

Several results mean the name exists in more than one package. Choose the one the
guide's context implies. Choose only GA APIs, as explained in "Use only GA APIs".

The example app tracks the latest NavSDK release, which may be newer than
2.7.2. When an import from it does not compile, use the index instead.
Do not decompile SDK artifacts to discover imports.

### Jetpack Compose

The guides and code samples are written for Jetpack Compose. If the project uses Android Views, tell the user that Compose is the recommended approach and that the samples may not work with Views. Point them to the migration guide from Views to Compose: https://docs.tomtom.com/navigation/android/guides/map-display/map-display-for-compose/migration-guide.md

### Working with the documentation

Treat the fetched guide pages as the primary source of truth when answering implementation questions, reviewing code, designing feature integrations, and troubleshooting issues. Use the official code samples whenever available. Generate code that follows the documented NavSDK patterns rather than general Android knowledge or patterns from older SDK versions.

Automates a NavSDK (Android) version migration for the project in the
current working directory: reads release notes (and migration guides, when
a major version boundary is crossed), builds a plan scoped to what this
specific codebase actually uses, and (only on explicit request) applies
it and offers a clean rollback. The skill does not build or run tests:
only the integrator knows the correct build variant/flavor for their
project, so that verification stays on their end, after this.

**Supported versions:** NavSDK 1.25 and newer. Migrations from versions
older than 1.25 are not supported.

### Why this skill exists

Asked to migrate a NavSDK version without it, an agent typically edits
code from its own memory of the API rather than the release notes for
the versions actually in between, searches the open web or its own
training data for "what changed" instead of the SDK's actual published
documentation, invents a plausible-sounding replacement for a renamed
or removed symbol instead of verifying one exists, and applies the
result directly with no reviewable plan and no way back out. This
skill fixes all four: every fetch goes through one authoritative
source, the real published DevPortal (`<base_url>`, never a web search
or the model's own memory); every change traces to an exact, quoted
sentence from it; what it cannot resolve is marked uncertain instead of
guessed; and nothing touches a file before the integrator has seen the
plan and a clean rollback point exists.

Two on-disk outputs: `sdk-migration-plan.md` is the working proposal
(steps 3–6) and accumulation checkpoint, disposable once applied.
`sdk-migration-summary.md` (step 8) is the durable record: citations,
versions migrated, keep/rollback decision. It survives a rollback.

A migration spanning a major-version boundary isn't one "major step": it's
minor steps up to the boundary, one major step at the boundary, then minor
steps after (source rules per step type are in step 4a).

`<base_url>` (used in every command below) is `https://docs.tomtom.com`
(the real, published DevPortal, not the local mirror or staging).

`<api_reference_base>` (used only in step 4b's API-reference lookups)
is `https://developer.tomtom.com/assets/downloads/tomtom-sdks/android/api-reference`.
Every build under it is a full `X.Y.Z` patch version, exactly as it
appears in a `# Version X.Y.Z` release-note heading (never a bare `X.Y`
minor line).

### Fetching a doc URL

Used throughout. Always `curl`, never `WebFetch` : `WebFetch` returns a
model's summary of a page, not its raw text, and
every citation this skill makes must be an exact quote, never a
paraphrase. A cache is kept for the same reason: the exact raw text a
quote came from stays on disk to be checked against later : temporary,
removed at `<project_root>/.navsdk-migration-cache` whenever the run
ends, whether that's step 9, an earlier stop (steps 1–3's guards, step
6's "Reference only"), or a fetch failure below.

Run `scripts/fetch-doc.sh "<url>" "<project_root>/.navsdk-migration-cache"`.
It computes the cache filename, reuses an existing cache file instead of
re-fetching, and otherwise `curl`s the URL into the cache. On success it
prints the cache file's path on stdout : `Read` that path. On failure
(non-zero exit, nothing written to the cache) it prints why on stderr :
stop and tell the integrator the docs source at `<base_url>` is
unreachable; don't continue with missing content. Remove the cache
before stopping.

Below, "fetch `<url>`" means this whole sequence.

## Step map

| # | Step | Reads | Writes |
|---|---|---|---|
| 1 | Resolve versions | project Gradle files, `llms.txt` | : |
| 2 | Clean-tree check | `git status` | : |
| 3 | Discovery | `llms.txt` | `sdk-migration-plan.md` (frontmatter) |
| 4 | Accumulation | release notes, migration guide, project source, API-reference index, plan frontmatter | `sdk-migration-plan.md` (body + `navsdk_tier`/`map_display_variant`/`versions_processed`) |
| 5 | Present the plan | `sdk-migration-plan.md` | plan `status:` + body (`## Needs your review`) + chat response |
| 6 | Integrator decides | integrator's answer, `sdk-migration-plan.md` | `sdk-migration-plan.md` (`Status` per entry); removes cache if Reference only |
| 7 | Apply | `sdk-migration-plan.md` | project files, plan `status:` (`Status` per entry) |
| 8 | Present the summary | `sdk-migration-plan.md` | plan `status:` + `sdk-migration-summary.md` |
| 9 | Keep or roll back | integrator's answer | `sdk-migration-summary.md` (`decision`), maybe `git reset`, removes cache |

## Workflow

### 1. Resolve versions and confirm with the integrator

*Why: every later step depends on an accurate source/target : a wrong
version here silently corrupts the whole plan.*

Quick look for the current NavSDK version: `Grep` Gradle files
(`**/*.gradle.kts`, `**/*.gradle`, `**/*.toml`) for `com.tomtom.sdk` or
`com.tomtom.navigation`, then read whatever shape the match is in:
- **Inline coordinate** (e.g. `"com.tomtom.sdk:init:2.4.2"`, or
  `group = "com.tomtom.sdk", name = "init", version = "2.4.2"`) : the
  version is right there.
- **Version catalog** (`group = "com.tomtom.sdk"` with a separate
  `version.ref = "<key>"`) : resolve `<key>` against that same file's
  `[versions]` table.

Clean match → `AskUserQuestion`: "Detected NavSDK version `<version>` in
`<file>:<line>` : is this correct?" with options **Yes, use this
version** and **No, I'll specify the version** (the built-in "Other"
option covers typing the actual version).

Don't chase anything more complex than that (no match, an unusual setup,
...) : tell the integrator the version couldn't be auto-detected and ask
them directly for the current version.

If no target version was given, resolve it directly from the docs index:
fetch `<base_url>/llms.txt`, find the `## Maps and Navigation SDK for
Android` section : a list including one `- [Release notes <minor-line>]
(<url>): ...` entry per published minor line, sorted newest-first : and
take its first such entry. Fetch that line's release note and use its
most recent `# Version X.Y.Z - date` heading as the target
version, as published.

`AskUserQuestion`: "Resolved target version `<version>` (latest published
release) : proceed with this?" with options **Yes, use this version** and
**No, I'll specify a target version**.

If `source_version` and `target_version` are exactly identical, stop:
tell the integrator there's nothing to migrate. Remove the cache before
stopping.

### 2. Clean-tree check and rollback reference

*Why: guarantees a real rollback point and never overwrites the
integrator's own uncommitted work.*

Plain git commands, no wrapper script needed:

```
git -C <project_root> status --porcelain -- ':/' \
  ':!.navsdk-migration-cache' \
  ':!sdk-migration-plan.md' \
  ':!sdk-migration-summary.md'
```
If this prints anything, stop and ask the integrator to commit or stash
their changes before proceeding : do not continue with a dirty tree.
Remove the cache before stopping.

Check is repo-wide (`:/`) to match rollback scope : `git reset --hard`
affects entire repo. Exclusions (`:!`) are relative to `-C`, so they
match artifacts under `<project_root>` whether at repo root or in a
subdirectory.

Once clean, record the current HEAD:
```
git -C <project_root> rev-parse HEAD
```
Keep this SHA : it becomes the plan file's `rollback_sha` when you
initialize it in step 3, and is what step 9 rolls back to if asked.

### 3. Discovery

*Why: fixes the exact version list and boundary structure once, so
every later step works from a known, durable plan instead of
re-deriving it each time.*

Using the same cached `llms.txt` from step 1 (fetch it now the same way if
the integrator gave an explicit target and step 1's resolution was
skipped), run
`scripts/resolve-version-range.sh "<llms.txt cache path>" "<source_version>" "<target_version>"`.
It locates both versions by minor line among the `## Maps and Navigation
SDK for Android` section's `Release notes` entries (matching on
major.minor only, ignoring patch) and prints
`versions_planned`, oldest-first, one per line.

- Exit 2 → `source_version` and `target_version` are identical: stop,
  tell the integrator there's nothing to migrate. Remove the cache
  before stopping.
- Exit 3 → downgrade: `source_version` is already at or past
  `target_version`. Stop: downgrades aren't supported. Remove the cache
  before stopping.
- Exit 4 → one of the two versions isn't in the Releases list. Stop and
  tell the integrator which one, and that it couldn't be matched against
  the published minor lines. Remove the cache before stopping.
- Exit 5 → `source_version` is below the minimum supported version
  (1.25). Stop and tell the integrator this skill only supports
  migrations from NavSDK 1.25 and newer. Remove the cache before
  stopping.

If `<project_root>/sdk-migration-plan.md` exists, `Read` it. Resume only
if `schema_version` is 1, `source_version`/`target_version` match, and
`status` is `"accumulating"`. Otherwise, tell the integrator what
mismatched, ask to remove or overwrite, and stop (remove cache) if they
keep it.

If no plan or overwrite confirmed, `Write` it now with this list.
Frontmatter + empty body, per `references/migration-plan-schema.md`:

```markdown
---
schema_version: 1
source_version: "<source_version>"
target_version: "<target_version>"
docs_base_url: "<base_url>"
rollback_sha: "<sha from step 2>"
status: accumulating
navsdk_tier: null
map_display_variant: null
versions_planned: [<comma-separated minor-line list, oldest-first, each quoted>]
versions_processed: []
generated_at: "<current UTC timestamp : get it via `date -u +%Y-%m-%dT%H:%M:%SZ`>"
updated_at: "<same timestamp>"
---
```

### 4. Accumulation : process each version in order

*Why: this is where every plan entry gets built, one version at a time,
each citing its exact source.*

For each version in `versions_planned` not yet in `versions_processed`
(`Read` the plan file's frontmatter to check), in order: read
`references/accumulation.md` and follow its 4a–4d procedure to build
that version's `## Version <version>` plan entry before moving to the
next version.

### 5. Present the plan

*Why: nothing gets applied without the integrator seeing exactly what
changed and why, plus the plan's own stated limitation.*

Once all versions are processed, `Edit` the plan file's `status:` line to
`ready_for_review`.

**Compile a `## Needs your review` section** and `Edit` it into the plan
file, above the first `## Version` section. Run
`scripts/select-plan-entries.sh "<plan path>" review` and write one line
per record it prints: `[Uncertain]` or `[Guide-fallback]` or
`[Missing precondition]` (based on the confidence/precondition field),
then `Version <version>` and the entry heading, per
`references/migration-plan-schema.md`.

Then read the full `sdk-migration-plan.md` back and present it to the
integrator, leading with the `## Needs your review` section, followed by
the rest: only changes that affect their code, exact files/locations,
the reason quoted from its source, organized version-by-version so each
change traces back to the release that introduced it.

**Always state this limitation plainly, not as a footnote**: the
relevance filter (step 4c) is a static text search : it can't see usage
that's constructed dynamically (reflection, a class/config name loaded at
runtime, code generated after a build step, a Gradle coordinate assembled
from external variables). A change missing from this plan may still apply
if the integrator's code reaches the API that way; tell them to check any
such usage themselves.

### 6. Integrator decides

*Why: applying code changes is not this skill's call to make alone.*

`AskUserQuestion`: "How would you like to proceed with this migration
plan?" with options:
- **Apply as-is** : apply every change in one pass
- **Customize first** : review and exclude specific items before applying
- **Reference only** : don't apply anything; use the plan as a manual guide

**Apply as-is** → proceed directly to step 7.
**Customize first** → ask the integrator in plain chat which entries to
exclude, identified by their `## Version` heading and the specific
change's own heading : except no-actionable-edit entries, which aren't
offered for exclusion at all (there's nothing to opt out of). Update
those entries' `Status` to `skipped-by-integrator` in the plan file,
then proceed to step 7.
**Reference only** → stop here: no `sdk-migration-summary.md` gets
written; the plan file's citations already serve as the reference.
Remove the cache before stopping.

### 7. Apply

*Why: turns the reviewed plan into real edits, in one traceable pass.*

`Read` the plan and verify `status: ready_for_review` : if not, stop and
tell the integrator the actual status. Then `Edit` `status:` to
`applying`. Run `scripts/select-plan-entries.sh "<plan path>" apply` and
apply exactly the entries it prints **in a single pass** : read and edit
each affected file directly. Do not apply incrementally per version. An
`uncertain` entry stays `Status: pending` even after this step : it's
still surfaced via `## Needs your review` regardless of `Status`. An
entry whose `Suggested change` states no edit is required still counts
as applied : no file edit needed, mark `Status: applied`. A `matched`
entry whose precondition wasn't found in the project (step 4c) is also
skipped by the script, same as `uncertain` : it stays `Status: pending`
for the integrator to apply by hand once they've confirmed the
precondition themselves.

**Version-pin literal.** As part of this same pass, replace the version
at the exact location step 1 identified (file:line, or version-catalog
key) with `target_version`. For any other Gradle file declaring the same
`com.tomtom.sdk`/`com.tomtom.navigation` coordinate (multi-module
projects), `Grep` by that coordinate name, not by the bare version
string.

After applying, `Edit` `status:` to `applied` and mark each applied
entry's `Status` as `applied` in the plan body : same file, same edit
pass.

### 8. Present the summary

*Why: a durable record that survives even a rollback, so the integrator
has something to refer back to regardless of outcome.*

`Read` the plan and verify `status: applied` : if not, stop and tell the
integrator the actual status. Then write
`<project_root>/sdk-migration-summary.md` : self-contained, so it makes
sense without the plan file around. See
`references/migration-summary-schema.md` for the exact shape : in brief:
the full version list migrated, every change *applied* (run
`scripts/select-plan-entries.sh "<plan path>" applied` to get the list,
then read each entry's body for its quote and affected files), and
anything left for manual attention (skipped items, `uncertain`-confidence
entries, entries with missing preconditions from the `review` mode
output). No build/test outcome : building and testing is the integrator's
own responsibility, on their own project setup. Leave its `decision`
field pending : step 9 fills that in.

Present the same content to the integrator directly in this response, and
`Edit` the plan file's `status:` line to `verified`.

### 9. Keep or roll back

*Why: the integrator, not the skill, decides whether the result is
worth keeping.*

`AskUserQuestion`: "Keep the applied changes, or roll back?" with options
**Keep** (leave changes in the working tree, uncommitted) and **Roll
back** (reset to the pre-migration state : destructive). Either way,
`Edit` `sdk-migration-summary.md`'s `decision` field (`keep` or
`rolled_back`) and Decision section (`keep (uncommitted)` or `rolled
back to <rollback_sha>`) with the outcome.

- **Keep**: leave the applied changes uncommitted in the working tree : the
  integrator commits them however/whenever they choose. Do not auto-commit.
  `sdk-migration-plan.md` can be deleted once the integrator is satisfied,
  or kept alongside the summary for extra detail.
- **Roll back**: first verify the SHA exists:
  ```
  git -C <project_root> cat-file -e <rollback_sha>
  ```
  If this fails, stop and tell the integrator the rollback point is gone
  (likely rebased/force-pushed since step 2). Otherwise, after the
  integrator has explicitly confirmed the choice, run:
  ```
  git -C <project_root> reset --hard <rollback_sha>
  git -C <project_root> clean -fd -e sdk-migration-summary.md .
  ```
  The `-e` exclusion keeps `sdk-migration-summary.md`, and the `.` limits
  cleaning to `<project_root>` and its subdirectories. Every other
  untracked artifact from the attempt is swept away.

Either way, finish by removing the doc cache:
```
rm -rf <project_root>/.navsdk-migration-cache
```

## Reference material

- `references/accumulation.md` : the full step 4 (4a–4d) procedure for
  building one version's plan entry; read it when step 4 says to process
  a version.
- `references/migration-plan-schema.md` : full `sdk-migration-plan.md`
  schema (frontmatter fields, per-change entry shape).
- `references/migration-summary-schema.md` : full `sdk-migration-summary.md`
  schema (the durable, self-contained record written at step 8).
- `scripts/fetch-doc.sh` : fetches a doc URL into the cache, or reuses it;
  used by every "fetch `<url>`" in this skill.
- `scripts/resolve-version-range.sh` : step 3's `versions_planned` list.
- `scripts/resolve-version-step.sh` : step 4a's minor/major classification
  and release-note patch bounds.
- `scripts/select-release-subsections.sh` : step 4a's per-version
  release-note filtering.
- `scripts/resolve-api-member.sh` : step 4b's API-reference lookup for a
  change with no full before/after signature.
- `scripts/select-plan-entries.sh` : filters plan entries by confidence,
  status, and precondition for steps 5, 7, and 8.
