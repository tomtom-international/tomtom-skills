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

# TomTom AI Skills

Official TomTom skills for AI coding agents.

TomTom AI Skills are sets of instructions that teach your AI coding agent how to build with TomTom products. With a skill installed, the agent writes code that follows the official TomTom guides and APIs.

The skills follow the open [Agent Skills specification](https://agentskills.io), so they work with Claude Code, GitHub Copilot, Cursor, Codex, Gemini CLI, and other agents that support skills.

## Products

| Product | Platform | Skills |
| --- | --- | --- |
| [Maps and Navigation SDK](https://docs.tomtom.com/maps-and-navigation-sdk) | Android | [7 skills](#maps-and-navigation-sdk-for-android) |


## Install the skills

You can install the skills with the `skills` CLI or manually. We recommend the `skills` CLI, as this will make sure skills are both kept up to date and appropriately placed in your directory structure for your agent to find.

### Skills CLI

The [`skills` CLI](https://github.com/vercel-labs/skills) runs with `npx`, so you need [Node.js](https://nodejs.org) installed.

Run the following command from the root folder of your project. The CLI asks which skills to install and for which agents.

```bash
npx skills add tomtom-international/tomtom-ai-skills
```

Other common commands:

| Action | Command |
| --- | --- |
| List the skills in this repository | `npx skills add tomtom-international/tomtom-ai-skills --list` |
| Install one skill | `npx skills add tomtom-international/tomtom-ai-skills --skill <skill-name>` |
| Install all skills | `npx skills add tomtom-international/tomtom-ai-skills --all` |
| Install for one agent only | `npx skills add tomtom-international/tomtom-ai-skills -a claude-code` |
| List the installed skills | `npx skills list` |
| Update the installed skills | `npx skills update` |
| Remove a skill | `npx skills remove <skill-name>` |

By default, the CLI installs the skills in the current project. Add `-g` to install them for all your projects.

### Manual installation

Clone this repository and copy the skills you need into the skills folder of your agent:

```bash
git clone https://github.com/tomtom-international/tomtom-ai-skills.git
mkdir -p <skills-folder>
cp -r tomtom-ai-skills/skills/<skill-name> <skills-folder>
```

The following table lists the skills folders of common agents. For other agents, check the documentation of your agent.

| Agent | Project skills folder | Global skills folder |
| --- | --- | --- |
| Claude Code | `.claude/skills` | `~/.claude/skills` |
| GitHub Copilot | `.github/skills` | `~/.copilot/skills` |
| Cursor | `.agents/skills` | `~/.cursor/skills` |

## Use the skills

Your agent loads a skill automatically when your request matches what the skill covers. For example, "add search to my Android app" loads `maps-and-nav-sdk-android-search`.

You can also call a skill by name, followed by your request:

```text
/maps-and-nav-sdk-android-search update the searchClick method to search for EV charging stations nearby
```

## Available skills

### Maps and Navigation SDK for Android

Before you start, you need a TomTom API key and access to the SDK. See [Getting started](https://docs.tomtom.com/maps-and-navigation-sdk/android) in the developer portal.

| Skill | Description |
| --- | --- |
| [`maps-and-nav-sdk-android-project-setup`](skills/maps-and-nav-sdk-android-project-setup/SKILL.md) | Sets up an Android Studio project with the SDK dependencies. |
| [`maps-and-nav-sdk-android-initializing-the-sdk`](skills/maps-and-nav-sdk-android-initializing-the-sdk/SKILL.md) | Initializes and configures the SDK in your app. |
| [`maps-and-nav-sdk-android-map-display`](skills/maps-and-nav-sdk-android-map-display/SKILL.md) | Displays the map and customizes how it looks. |
| [`maps-and-nav-sdk-android-search`](skills/maps-and-nav-sdk-android-search/SKILL.md) | Adds search features such as fuzzy search, autocomplete, and POI search. |
| [`maps-and-nav-sdk-android-route-planning`](skills/maps-and-nav-sdk-android-route-planning/SKILL.md) | Plans routes, including alternative routes and EV routes. |
| [`maps-and-nav-sdk-android-turn-by-turn-navigation`](skills/maps-and-nav-sdk-android-turn-by-turn-navigation/SKILL.md) | Adds turn-by-turn navigation along a planned route. |
| [`maps-and-nav-sdk-android-version-migration`](skills/maps-and-nav-sdk-android-version-migration/SKILL.md) | Migrates your project to a newer SDK version, with your approval for each change. |

Each skill states the SDK version it was written for. If your project uses a different version, the skill warns you and offers to run `maps-and-nav-sdk-android-version-migration`.

## Feedback and contributions

We welcome feedback. To report a problem with a skill or suggest a new one, [open an issue](https://github.com/tomtom-international/tomtom-ai-skills/issues). The repository does not accept pull requests. See [CONTRIBUTING.md](CONTRIBUTING.md) for details.

For contact information, see [MAINTAINERS.md](MAINTAINERS.md).

## License

This project is licensed under the [Apache License 2.0](LICENSE).
