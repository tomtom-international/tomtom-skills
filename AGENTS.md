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

# AGENTS.md

This file tells AI coding agents what this repository contains and how to work with it. For the human-facing overview, see [README.md](README.md).

## What this repository is

`tomtom-international/tomtom-skills` holds the official TomTom skills for AI coding agents. Each skill is a folder with a `SKILL.md` file that follows the [Agent Skills specification](https://agentskills.io). A skill teaches an agent how to build with one TomTom product, following the official TomTom guides.

The repository holds skills only. It has no application code, build, or tests.

## Repository layout

```text
tomtom-skills/
├── README.md          # Product list and install instructions for humans
├── AGENTS.md          # This file
├── CONTRIBUTING.md    # How to give feedback
├── MAINTAINERS.md     # Contact information
├── LICENSE            # Apache-2.0
└── skills/
    └── <skill-name>/
        ├── SKILL.md      # Required: frontmatter and instructions
        ├── references/   # Optional: extra documents the skill loads on demand
        └── scripts/      # Optional: scripts the skill runs
```

All skills live directly under `skills/`, one folder per skill. There are no product subfolders. The product shows in the skill name prefix instead.

## Available skills

The [README](README.md#available-skills) lists the available skills, grouped by product. Skills for the Maps and Navigation SDK for Android use the prefix `tomtom-mapsnavsdk-android-`.

The skills point to each other. The `description` of each skill says what it does not cover and which skill to use instead. Follow those pointers rather than stretching one skill to cover another skill's task.

## Installing skills for a user

When a user asks you to install TomTom skills, use the [`skills` CLI](https://github.com/vercel-labs/skills), as described in the [README](README.md#install-the-skills). Install only the skills the task needs, not the whole repository.

If the user can't run `npx`, follow the [manual installation](README.md#manual-installation) steps in the README.

## Using a skill

- Read the whole `SKILL.md` before you change any code, and follow its steps in order.
- Load a file from `references/` or run a script from `scripts/` only when `SKILL.md` tells you to.
- Each skill states the SDK version it was written for. If the user's project uses a different version, warn the user and offer the product's version migration skill, for example `tomtom-mapsnavsdk-android-version-migration`.
- Each skill links the official TomTom documentation guides needed to implement the requested functionality.
- A TomTom API key is a secret. Never write it into source files or commit it. The setup skills show where to store it.

## Changing this repository

Do not edit the skills in this repository, and do not open pull requests. The repository does not accept them.

To report a problem or suggest a skill, open an issue as described in [CONTRIBUTING.md](CONTRIBUTING.md).

## Skill conventions

Every published skill follows these rules. They help you read the skills, and they describe what an issue about a skill should check.

- **Folder:** `skills/<skill-name>/SKILL.md`, and the folder name equals the skill `name`.
- **Name:** `<product-prefix>-<topic>`, lowercase letters, numbers, and hyphens only, unique across the repository. The CLI installs skills by name, so names must not clash.
- **Product prefixes:** `tomtom-mapsnavsdk-android-` for the Maps and Navigation SDK for Android. Each product gets its own prefix, and every prefix starts with `tomtom-`, so the skills do not clash with the skills of other vendors.
- **Frontmatter:** `name` and `description` are required. The `description` says what the skill does, when to use it, and when not to use it.
