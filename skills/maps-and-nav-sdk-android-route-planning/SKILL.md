---
name: maps-and-nav-sdk-android-route-planning
description: Plans routes with the TomTom Maps and Navigation SDK (NavSDK) Routing module in an Android app. Use when creating a RoutePlanner with TomTomSdk.createRoutePlanner, building route planning options with an itinerary, waypoints, avoid options, a vehicle, or a departure or arrival time, planning alternative routes, EV routes, route sections, custom routes, importing or exporting routes, or routes reconstructed from a polyline, or reviewing and troubleshooting code built on the NavSDK Routing module, including RoutingFailure errors. Not for adding the TomTom Maven repository, the SDK flavor, or the API key to the Gradle build (use maps-and-nav-sdk-android-project-setup), not for calling TomTomSdk.initialize (use maps-and-nav-sdk-android-initializing-the-sdk), not for drawing the route on the map (use maps-and-nav-sdk-android-map-display), not for navigating the route (use maps-and-nav-sdk-android-turn-by-turn-navigation), and not for search (use maps-and-nav-sdk-android-search).
license: Complete terms in LICENSE
metadata:
  last-updated: '2026-11-17'
---

# TomTom Maps and Navigation SDK for Android – Route Planning Skill

## General instructions for all NavSDK skills

### Check developer portal access

Before any version check or implementation step, verify that the TomTom developer portal is reachable by fetching https://docs.tomtom.com/llms.txt with curl. The index is large, so filter it with grep for `navigation/android` instead of reading it whole.

- If `llms.txt` is reachable, continue with the remaining checks.
- If `llms.txt` is not reachable, inform the user and recommend the following actions:
  - Verify network connectivity and access to the developer portal.
  - Check whether a VPN, firewall, proxy, or environment permissions restrict access.
  - If access cannot be restored, ask the user to provide the contents of the documentation pages this skill references, by opening the links and copying the content.

### Verify the NavSDK version

This skill was published for NavSDK **2.7.2**, and the online guides it points to describe that version.

1. Determine which NavSDK version the project uses: check the `com.tomtom.sdk` dependency versions in the Gradle version catalog (`gradle/libs.versions.toml`) or in the module build files.
2. If the project uses a version older than 2.7.2, tell the user that the project uses an outdated NavSDK version and that guidance from the online guides may not match the project's APIs or compile against them. Recommend upgrading to 2.7.2 and recommend the NavSDK migration skill to complete the upgrade.
3. If the project uses a version newer than 2.7.2, tell the user that the installed skills are outdated and that they should install the skills published for their NavSDK release.

Do not mix guidance across versions without telling the user.

### Non-recommended APIs

Prefer generally available (GA) APIs of the SDK flavor the app uses. To determine the flavor, look for a line like `missingDimensionStrategy("tomtom-sdk-version", "complete")` in the Android Gradle configuration files. Each of the following API categories needs a specific response.

#### Restricted APIs

**If using a restricted API** that is annotated with `@RestrictToExtendedFlavor(ExternalScope.LIBRARY_GROUP)`, and the user is using the complete flavor, warn the user that the API is available upon request, provide the Contact Sales link, https://www.tomtom.com/contact-sales?source_app=developerportal&source_product=tomtom-sdk-for-android, and make no changes in the code.

#### Non-GA APIs

**If an API is not generally available**, annotated with `@Experimental<Feature>Api`, `@Alpha<Feature>Api`, or `@Beta<Feature>Api` (for example `@BetaNavigationConfigurationApi`), prefer the GA alternative. Using such an API requires an `@OptIn` annotation in the app code, and without it the build fails with an opt-in error. If the task cannot be completed with GA APIs, warn the user that the API may change or be removed without a deprecation period and get explicit confirmation before writing any code that uses it.

#### Deprecated APIs

**If an API is deprecated**, warn the user and get explicit confirmation before writing any code that uses it, quoting the removal note from its documentation. Always propose the non-deprecated alternative. Deprecation may surface as a `@Deprecated` annotation (for example `@Deprecated("This will be removed from future releases after <Date>", level = DeprecationLevel.WARNING)`), as a Kotlin compiler warning during the build, or as a note in the online guides.

### Imports

A code sample may be followed by a link to the file in the TomTom example app
that it was taken from. To get the sample's imports, fetch only that file: replace
`github.com/` with `raw.githubusercontent.com/` and remove `/blob` from the link,
then keep the lines starting with `import com.tomtom.sdk`. Do not clone or browse
the repository.

If a symbol has no link and no linked file, look it up in the API reference search
index for NavSDK 2.7.2. The `description` field is the fully qualified name,
which is the import:

    curl -s https://developer.tomtom.com/assets/downloads/tomtom-sdks/android/api-reference/2.7.2/scripts/pages.json | grep -oE '"description":"com\.tomtom\.sdk[^"]*\.<Symbol>"' | sort -u

Several results mean the name exists in more than one package; choose the one the
guide's context implies. Beta APIs are not in the index.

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

2. Project Setup: Validate that the project has been configured according to the maps-and-nav-sdk-android-project-setup skill, if it exists, or according to the recommended https://docs.tomtom.com/navigation/android/getting-started/project-setup.md guide. If the project is not correctly configured, instruct the user to complete the setup with the maps-and-nav-sdk-android-project-setup skill, or with the project setup guide if that skill is not installed, before proceeding.

3. SDK Initialization: Validate that the SDK has been initialized according to the maps-and-nav-sdk-android-initializing-the-sdk skill, if it exists, or according to the recommended https://docs.tomtom.com/navigation/android/getting-started/initializing-and-configuring-the-sdk.md guide. If the SDK is not correctly initialized, instruct the user to initialize it with the maps-and-nav-sdk-android-initializing-the-sdk skill, or with the initialization guide if that skill is not installed, before proceeding.

If a prerequisite in step 2 or step 3 is missing, stop. Do not add route planning, setup, or initialization code. Tell the user which prerequisite is missing and which skill or guide completes it.

### Implementation

1. Follow the instructions provided in the official SDK documentation: [TomTom Maps and Navigation SDK - Routing quickstart](https://docs.tomtom.com/navigation/android/guides/routing/quickstart.md) and implement the requested functionality according to this guide, using the official code samples whenever available. For other routing features, such as planning a route with options, route sections, alternative routes, custom routes, importing and exporting routes, reconstructing a route from a polyline, and EV routes, use the guides whose URL contains `navigation/android/guides/routing`. This skill covers only route planning. Do not implement project setup, SDK initialization, map display, search, or navigation features. If the user asks for them, recommend the skill for that feature.

2. Build the project again to verify the changes with the same command used during the prerequisites. If the prerequisite step found no command that could run, do not try another command. Ask the user to build the project and share the build output.

   Do not report that the project builds unless you or the user ran the build and validated the success output.

   Fix only the build errors that come from the changes this skill made.
