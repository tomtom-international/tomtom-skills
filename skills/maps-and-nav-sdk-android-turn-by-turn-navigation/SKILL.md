---
name: maps-and-nav-sdk-android-turn-by-turn-navigation
description: Runs turn-by-turn navigation with the TomTom Maps and Navigation SDK (NavSDK) Navigation module in an Android app. Use when starting or stopping a navigation session with TomTomSdk.navigation, NavigationOptions, and a RoutePlan, showing the route and the navigation session on the Compose map with NavigationVisualization, listening to route progress, guidance instructions, lane guidance, announcements, route deviation, replanning, or waypoint and destination arrival, or reviewing and troubleshooting code built on the NavSDK Navigation module. Not for adding the TomTom Maven repository, the SDK flavor, or the API key to the Gradle build (use maps-and-nav-sdk-android-project-setup), not for calling TomTomSdk.initialize (use maps-and-nav-sdk-android-initializing-the-sdk), not for adding or configuring the map itself (use maps-and-nav-sdk-android-map-display), not for planning a route without navigating it (use maps-and-nav-sdk-android-route-planning), and not for search (use maps-and-nav-sdk-android-search).
license: Complete terms in LICENSE
metadata:
  last-updated: '2026-11-17'
---

# TomTom Maps and Navigation SDK for Android – Turn-by-Turn Navigation Skill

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

4. Map Display: Validate that the application shows a Compose map according to the maps-and-nav-sdk-android-map-display skill, if it exists, or according to the recommended https://docs.tomtom.com/navigation/android/getting-started/displaying-your-first-map.md guide. The route and the navigation session are drawn on that map. If no map is shown, instruct the user to add the map with the maps-and-nav-sdk-android-map-display skill, or with the map display guide if that skill is not installed, before proceeding.

5. Route Planning: Validate that the application plans a route according to the maps-and-nav-sdk-android-route-planning skill, if it exists, or according to the recommended https://docs.tomtom.com/navigation/android/guides/routing/quickstart.md guide. If the application does not plan routes, instruct the user to add route planning with the maps-and-nav-sdk-android-route-planning skill, or with the routing quickstart guide if that skill is not installed, before proceeding.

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
