# minecraft-web-replica-android

Android WebView wrapper for [`minecraft-web-replica`](https://github.com/qwerrrtttyyy/minecraft-web-replica).

The game source, TypeScript/three.js engine, web build, and tests remain in the main web repository. This repository contains only the Android host: an `Activity` + `WebView` shell, Gradle project, launcher icons, splash resources, a small read-only native bridge, and scripts for copying the built web distribution into the APK assets.

## Architecture

- `app/src/main/java/com/qwerrrtttyyy/mcreplica/MainActivity.java`: WebView lifecycle, back navigation, screen wake lock, immersive full-screen mode, local storage, instance-state restoration, and local asset loading.
- `app/src/main/assets/public/`: generated web assets populated from the main repository's web build. This directory is not committed.
- `app/build.gradle`: Android application module configuration.
- `gradle/wrapper/`: pinned Gradle wrapper.
- `.github/workflows/android.yml`: debug APK CI workflow.

## WebView configuration

The host WebView enables JavaScript, DOM storage, database storage, local file access for packaged assets, wide viewport, and default caching. Built-in zoom controls are disabled. WebView contents debugging is enabled only in debug builds; release builds disable it.

## Native bridge

The web layer can call the read-only bridge exposed as `window.AndroidShell`:

| Method | Returns | Purpose |
|---|---|---|
| `getPlatform()` | `"android"` | Identify the Android host from the web layer |
| `getAppVersion()` | Version name string | Match the installed app version |
| `getAppVersionCode()` | Integer version code | Compare installed build revisions |
| `getDeviceModel()` | Device model string | Diagnostics or platform-specific tuning |
| `getScreenWidth()` | Integer pixels | Current screen width |
| `getScreenHeight()` | Integer pixels | Current screen height |

The bridge exposes no write operation, permission request, or native API control by default.

## Requirements

- JDK 17
- Android SDK Platform 34
- Android SDK Build-Tools 34.0.0
- Android Platform-Tools
- Gradle 8.2.1 (provided by the wrapper)

## Local build

1. Build the web distribution in the main `minecraft-web-replica` repository.
2. Copy the web output into this Android project:

   ```bash
   ./scripts/copy-web-dist.sh /path/to/web/dist
   ```

3. Build the debug APK:

   ```bash
   ./gradlew :app:assembleDebug
   ```

## Permissions and packaging

- The shell packages the game locally and does not currently request internet permission. Add an internet permission only if a future web build requires remote resources.
- `local.properties`, build outputs, `.gradle/`, signing material, and copied web assets are ignored by Git.
- Release signing keys must remain outside version control.

## Release checklist

- Confirm `applicationId`, namespace, app name, `versionCode`, and `versionName` are final.
- Verify the WebGL viewport, touch input, back navigation, local storage, and screen wake behavior on a device.
- Build a release APK or App Bundle with a separate release keystore.
- Update the CI web-asset step if the main repository should be cloned and built during CI.
