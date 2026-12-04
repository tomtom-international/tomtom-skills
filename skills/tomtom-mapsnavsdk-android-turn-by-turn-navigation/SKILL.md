---
name: tomtom-mapsnavsdk-android-turn-by-turn-navigation
description: Runs turn-by-turn navigation with the TomTom Maps and Navigation SDK (NavSDK) Navigation module in an Android app. Use when starting or stopping a navigation session with TomTomSdk.navigation, NavigationOptions, and a RoutePlan, showing the route and the navigation session on the Compose map with NavigationVisualization, listening to route progress, guidance instructions, lane guidance, announcements, route deviation, replanning, or waypoint and destination arrival, or reviewing and troubleshooting code built on the NavSDK Navigation module. Not for adding the TomTom Maven repository, the SDK flavor, or the API key to the Gradle build (use tomtom-mapsnavsdk-android-project-setup), not for calling TomTomSdk.initialize (use tomtom-mapsnavsdk-android-initializing-the-sdk), not for adding or configuring the map itself (use tomtom-mapsnavsdk-android-map-display), not for planning a route without navigating it (use tomtom-mapsnavsdk-android-route-planning), and not for search (use tomtom-mapsnavsdk-android-search).
license: Apache-2.0
metadata:
  last-updated: '2026-12-04'
  sdk-version: '2.7.2'
---

# TomTom Maps and Navigation SDK for Android – Turn-by-Turn Navigation Skill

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
2. If the project uses a version older than 2.7.2, tell the user that the project uses an outdated NavSDK version and that guidance from the online guides may not match the project's APIs or compile against them. Recommend upgrading to 2.7.2 with the `tomtom-mapsnavsdk-android-version-migration` skill.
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

    curl -sL https://docs.tomtom.com/files/downloads/tomtom-sdks/android/api-reference/2.7.2/scripts/pages.json | grep -oE '"description":"com\.tomtom\.sdk[^"]*\.<Symbol>"' | sort -u

Several results mean the name exists in more than one package. Choose the one the
guide's context implies. Choose only GA APIs, as explained in "Use only GA APIs".

The example app tracks the latest NavSDK release, which may be newer than
2.7.2. When an import from it does not compile, use the index instead.
Do not decompile SDK artifacts to discover imports.

### Jetpack Compose

The guides and code samples are written for Jetpack Compose. If the project uses Android Views, tell the user that Compose is the recommended approach and that the samples may not work with Views. Point them to the migration guide from Views to Compose: https://docs.tomtom.com/navigation/android/guides/map-display/map-display-for-compose/migration-guide.md

### Working with the documentation

Treat the fetched guide pages as the primary source of truth when answering implementation questions, reviewing code, designing feature integrations, and troubleshooting issues. Use the official code samples whenever available. Generate code that follows the documented NavSDK patterns rather than general Android knowledge or patterns from older SDK versions.

## Implementation instructions

### Prerequisites

Before implementing any functionality defined by this skill, verify that all prerequisites have been completed.

Prerequisites include:

1. Build the project before you change any file. Inspect the project root to choose the build command, using the first row that matches, and use the same command again during the implementation validation step:

   | Project structure | Build command | Success output |
   | --- | --- | --- |
   | `gradlew` (macOS, Linux) or `gradlew.bat` (Windows) next to `settings.gradle.kts` or `settings.gradle` | `./gradlew assembleDebug` or `gradlew.bat assembleDebug` | `BUILD SUCCESSFUL` |
   | `settings.gradle.kts`, `settings.gradle`, `build.gradle.kts`, or `build.gradle` with no wrapper, and `gradle --version` succeeds | `gradle assembleDebug` | `BUILD SUCCESSFUL` |
   | `MODULE.bazel` or `WORKSPACE`, with an `android_binary` target | `bazel query 'kind(android_binary, //...)'` to find the target, then `bazel build <target>` | `Build completed successfully` |

   If no row matches, ask the user to share the build command. If the build cannot run in this environment, ask the user to build the project and share the build output. If the user already shared the output of a failing build, use that output as the result of this step. Then act on the result:

    - If the build succeeds, continue with the next step.
    - If the build fails only with TomTom setup errors, validate the setup as explained in the next steps.
    - If the build fails with any other error, do not change any file and do not try to fix the errors. Stop, show the user the errors, ask them to fix the errors, and then ask to run the skill again.
    - If no build command can run and the user has not shared output, continue. In your final reply, state that no baseline build ran before your changes.

2. Project Setup: Validate that the project has been configured according to the tomtom-mapsnavsdk-android-project-setup skill, if it exists, or according to the recommended https://docs.tomtom.com/navigation/android/getting-started/project-setup.md guide. If the project is not correctly configured, instruct the user to complete the setup with the tomtom-mapsnavsdk-android-project-setup skill, or with the project setup guide if that skill is not installed, before proceeding.

3. SDK Initialization: Validate that the SDK has been initialized according to the tomtom-mapsnavsdk-android-initializing-the-sdk skill, if it exists, or according to the recommended https://docs.tomtom.com/navigation/android/getting-started/initializing-and-configuring-the-sdk.md guide. If the SDK is not correctly initialized, instruct the user to initialize it with the tomtom-mapsnavsdk-android-initializing-the-sdk skill, or with the initialization guide if that skill is not installed, before proceeding.

4. Map Display: Validate that the application shows a Compose map according to the tomtom-mapsnavsdk-android-map-display skill, if it exists, or according to the recommended https://docs.tomtom.com/navigation/android/getting-started/displaying-your-first-map.md guide. The route and the navigation session are drawn on that map. If no map is shown, instruct the user to add the map with the tomtom-mapsnavsdk-android-map-display skill, or with the map display guide if that skill is not installed, before proceeding.

5. Route Planning: Validate that the application plans a route according to the tomtom-mapsnavsdk-android-route-planning skill, if it exists, or according to the recommended https://docs.tomtom.com/navigation/android/guides/routing/quickstart.md guide. If the application does not plan routes, instruct the user to add route planning with the tomtom-mapsnavsdk-android-route-planning skill, or with the routing quickstart guide if that skill is not installed, before proceeding.

If a prerequisite in steps 2 to 5 is missing, stop. Do not add navigation, setup, initialization, map, or route planning code. Tell the user which prerequisite is missing and which skill or guide completes it.

### Implementation

1. Follow the instructions provided in the official SDK documentation: [TomTom Maps and Navigation SDK - Turn-by-turn navigation quickstart](https://docs.tomtom.com/navigation/android/guides/navigation/quickstart.md) and implement the requested functionality according to this guide, using the official code samples whenever available.

   Read the quickstart together with the guides below. List their index entries with this command. It keeps only the routing and navigation entries of the index whose title is one of the five guides below:

    ```bash
    curl -s https://docs.tomtom.com/llms.txt \
      | grep -E 'navigation/android/guides/(routing|navigation)/' \
      | grep -E '^- \[(Planning a route|Turn-by-turn instructions|Turn-by-turn navigation quickstart|Turn-by-turn navigation|Safety locations visualization \(Compose\))\]'
    ```

   The command prints the five entries in index order. Fetch the URL of each entry with `curl -s <url>`, in the order below, which goes from planning the route to running and showing a navigation session:

    1. Planning a route: `RoutePlanner`, `Itinerary`, waypoints, and `RoutePlanningOptions`.
    2. Turn-by-turn instructions: the route planning options a route needs before navigation can produce instructions and lane guidance.
    3. Turn-by-turn navigation quickstart: `TomTomSdk.navigation` and starting the navigation session.
    4. Turn-by-turn navigation: listeners, starting and stopping navigation, `setActiveRoutePlan`, lane-level guidance, and arrival.
    5. Safety locations visualization (Compose): the page that shows `NavigationVisualization` and `NavigationVisualizationInfrastructure`, which draw both the route and the navigation session on the map.

   Retrieve other guides only when the task needs them. List the navigation, routing, and location entries of the index, each with its one-line description, with this command:

    ```bash
    curl -s https://docs.tomtom.com/llms.txt \
      | grep -E 'navigation/android/guides/(navigation|routing|location)/'
    ```

    - Fetch with `curl -s <url>` only the pages whose description matches the task, such as replanning, voice instructions, traffic on the route, location permissions, or a custom `LocationProvider`. Do not retrieve the other pages up front, because most of them are unrelated to a first navigation session.
    - For traffic and safety locations, use only the pages whose URL contains `navigation-visualization-for-compose`. The top-level traffic and safety locations pages describe the Views API and declare a different visualization artifact.

   This skill covers only turn-by-turn navigation. Do not implement project setup, SDK initialization, map display, route planning, or search features. There are two exceptions, both described in step 2: adding `guidanceOptions` to the existing route planning options, and adding the location permission. If the user asks for the other features, recommend the skill for that feature.

2. Build the project again to verify the changes with the same command used during the prerequisites. If the prerequisite step found no command that could run, do not try another command. Ask the user to build the project and share the build output.

   Do not report that the project builds unless you or the user ran the build and validated the success output.

   Fix only the build errors that come from the changes this skill made.
