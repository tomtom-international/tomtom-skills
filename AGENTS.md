<!--
© 2026 TomTom NV. All rights reserved.

This software is the proprietary copyright of TomTom NV and its subsidiaries and may be
used for internal evaluation purposes or commercial use strictly subject to separate
license agreement between you and TomTom NV. If you are the licensee, you are only permitted
to use this software in accordance with the terms of your license agreement. If you are
not the licensee, you are not authorized to use this software in any manner and should
immediately return or destroy it.
-->

# AGENTS.md

This file tells AI coding agents what this repository contains and how to work with it. For the human-facing overview, see [README.md](README.md).

## What this repository is

`tomtom-international/tomtom-ai-skills` holds the official TomTom skills for AI coding agents. Each skill is a folder with a `SKILL.md` file that follows the [Agent Skills specification](https://agentskills.io). A skill teaches an agent how to build with one TomTom product, following the official TomTom guides.

The repository holds skills only. It has no application code, build, or tests.

## Repository layout

```text
tomtom-ai-skills/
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

### Maps and Navigation SDK for Android (prefix `maps-and-nav-sdk-android-`)

| Skill | Use it to |
| --- | --- |
| `maps-and-nav-sdk-android-project-setup` | Add the SDK to an Android Studio project: the TomTom Maven repository, the `com.tomtom.sdk` dependencies, the SDK flavor, and the API key. |
| `maps-and-nav-sdk-android-initializing-the-sdk` | Call `TomTomSdk.initialize` and create the `SdkConfiguration`. |
| `maps-and-nav-sdk-android-map-display` | Add the `TomTomMap` composable and configure the camera, style, markers, layers, and gestures. |
| `maps-and-nav-sdk-android-search` | Add fuzzy search, autocomplete, POI search, reverse geocoding, and EV charging station search. |
| `maps-and-nav-sdk-android-route-planning` | Plan routes, including alternative routes, EV routes, and routes with waypoints. |
| `maps-and-nav-sdk-android-turn-by-turn-navigation` | Start a navigation session and listen to route progress, guidance, and arrival. |
| `maps-and-nav-sdk-android-version-migration` | Migrate a project to a newer SDK version, with the user's approval for each change. |

The skills point to each other. The `description` of each skill says what it does not cover and which skill to use instead. Follow those pointers rather than stretching one skill to cover another skill's task.

## Installing skills for a user

When a user asks you to install TomTom skills, use the [`skills` CLI](https://github.com/vercel-labs/skills). It needs Node.js.

```bash
# Install one skill in the current project.
npx skills add tomtom-international/tomtom-ai-skills --skill <skill-name>

# List the skills in this repository.
npx skills add tomtom-international/tomtom-ai-skills --list

# Update the installed skills.
npx skills update
```

Add `-g` to install for all the user's projects instead of only the current one. Add `-a <agent>` (for example `-a claude-code`) to install for one agent only. Install only the skills the task needs, not the whole repository.

If the user can't run `npx`, copy the skill folder from `skills/<skill-name>/` into the agent's skills folder. The [README](README.md#manual-installation) lists the folders for common agents.

## Using a skill

- Read the whole `SKILL.md` before you change any code, and follow its steps in order.
- Load a file from `references/` or run a script from `scripts/` only when `SKILL.md` tells you to.
- Each skill states the SDK version it was written for. If the user's project uses a different version, warn the user and offer the product's version migration skill, for example `maps-and-nav-sdk-android-version-migration`.
- Each skill links the official TomTom documentation guides needed to implement the requested functionality. 
- A TomTom API key is a secret. Never write it into source files or commit it. The setup skills show where to store it.

## Changing this repository

Do not edit the skills in this repository, and do not open pull requests. The repository does not accept them.

To report a problem or suggest a skill, open an issue as described in [CONTRIBUTING.md](CONTRIBUTING.md). Include the skill name, the agent you used, the SDK version, and what went wrong.

## Skill conventions

Every published skill follows these rules. They help you read the skills, and they describe what an issue about a skill should check.

- **Folder:** `skills/<skill-name>/SKILL.md`, and the folder name equals the skill `name`.
- **Name:** `<product-prefix>-<topic>`, lowercase letters, numbers, and hyphens only, unique across the repository. The CLI installs skills by name, so names must not clash.
- **Product prefixes:** `maps-and-nav-sdk-android-` for the Maps and Navigation SDK for Android. Each product get their own prefix.
- **Frontmatter:** `name` and `description` are required. The `description` says what the skill does, when to use it, and when not to use it.
