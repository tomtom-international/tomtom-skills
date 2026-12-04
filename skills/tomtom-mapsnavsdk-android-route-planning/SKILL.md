---
name: tomtom-mapsnavsdk-android-route-planning
description: Plans routes with the TomTom Maps and Navigation SDK (NavSDK) Routing module in an Android app. Use when creating a RoutePlanner with TomTomSdk.createRoutePlanner, building route planning options with an itinerary, waypoints, avoid options, a vehicle, or a departure or arrival time, planning alternative routes, EV routes, route sections, custom routes, importing or exporting routes, or routes reconstructed from a polyline, or reviewing and troubleshooting code built on the NavSDK Routing module, including RoutingFailure errors. Not for adding the TomTom Maven repository, the SDK flavor, or the API key to the Gradle build (use tomtom-mapsnavsdk-android-project-setup), not for calling TomTomSdk.initialize (use tomtom-mapsnavsdk-android-initializing-the-sdk), not for drawing the route on the map (use tomtom-mapsnavsdk-android-map-display), not for navigating the route (use tomtom-mapsnavsdk-android-turn-by-turn-navigation), and not for search (use tomtom-mapsnavsdk-android-search).
license: Apache-2.0
metadata:
  last-updated: '2026-12-04'
  sdk-version: '2.7.2'
---

# TomTom Maps and Navigation SDK for Android – Route Planning Skill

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

If a prerequisite in step 2 or step 3 is missing, stop. Do not add route planning, setup, or initialization code. Tell the user which prerequisite is missing and which skill or guide completes it.

### Implementation

1. Follow the instructions provided in the official SDK documentation: [TomTom Maps and Navigation SDK - Routing quickstart](https://docs.tomtom.com/navigation/android/guides/routing/quickstart.md) and implement the requested functionality according to this guide, using the official code samples whenever available. For other routing features, such as planning a route with options, route sections, alternative routes, custom routes, importing and exporting routes, reconstructing a route from a polyline, and EV routes, use the guides whose URL contains `navigation/android/guides/routing`. This skill covers only route planning. Do not implement project setup, SDK initialization, map display, search, or navigation features. If the user asks for them, recommend the skill for that feature.

2. Build the project again to verify the changes with the same command used during the prerequisites. If the prerequisite step found no command that could run, do not try another command. Ask the user to build the project and share the build output.

   Do not report that the project builds unless you or the user ran the build and validated the success output.

   Fix only the build errors that come from the changes this skill made.
