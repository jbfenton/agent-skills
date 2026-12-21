---
name: jbf-mobile-app
description: Sets up and changes the project around a React Native app (Expo setup and development builds, Expo Router structure, auth gates and deep links, native libraries and config plugins, permissions, environment variables, fonts and icons, monorepo dependencies, EAS builds and over-the-air updates), then proves both platforms build and launch. Use when starting a React Native or Expo app, adding a library with native code or a device capability, restructuring routes or deep links, changing app config or secrets, or preparing a build or update.
---

# Mobile app

The native project is **reproducible**: everything in the iOS and Android folders comes from the app config, config plugins and installed packages, so a fresh prebuild gives the same app. Change the inputs, never the generated output, and prove the result builds and launches on both platforms.

**The project wins.** Follow its workflow (Expo with prebuild, committed native folders, or bare React Native), its router, its EAS profiles and its package manager. Screens belong to `jbf-mobile-ui`; server data to `jbf-ui-data`.

## 1. Find what's already true

Read `package.json`, the app config (`app.json`, `app.config.ts`), `eas.json`, and whether `ios/` and `android/` are committed or generated. List:

- the Expo SDK and React Native versions, and whether Expo Go or a development build is used
- the workflow: generated native folders (prebuild), committed native folders, or bare React Native without Expo modules
- Expo Router or React Navigation, and the route tree
- the config plugins in use, the environment variable setup, and the EAS build profiles and update channels
- whether it's a monorepo, and where the app package sits

This step is done when each item is listed. When the installed versions are newer than these references, their docs win.

## 2. Classify the request

- **New app:** read `references/setup.md`, then every step.
- **Native capability** (camera, notifications, location, payments, a native SDK): `references/native.md`.
- **Routing** (structure, auth gates, deep links, typed routes): `references/routing.md`.
- **Configuration** (environment variables, secrets, fonts, icons, splash, app identity, monorepo dependencies): `references/config.md`.
- **Build or update:** `references/builds.md`.

## 3. Plan the change

Write down what it touches:

- packages to install, with `npx expo install` so versions match the SDK
- config plugins and app config entries
- permissions, each with the user-facing reason text
- environment variables, and which are public (bundled) and which stay on a server
- whether native code changes, which means a new development build and a new runtime version

This step is done when the list is complete and the user has seen any new permission text or third-party service.

## 4. Build and prove

Make the change, then:

1. `npx expo-doctor` passes (Expo projects).
2. `npx expo prebuild --clean` succeeds when native folders are generated. Check `.gitignore` covers `/ios` and `/android` in that case, so the output isn't committed.
3. The development build compiles and launches on an iOS simulator and an Android emulator (`npx expo run:ios`, `npx expo run:android`, or the project's EAS development profile).
4. The new capability works: the permission prompt appears with the right text, the deep link opens the right screen, the variable reaches the code.

If a simulator, emulator or build tool is missing, stop and tell the user what can't be proven yet, and ask whether to set it up or finish unverified.

## Done

The final reply is the evidence. It contains:

- the workflow and versions from step 1
- the plan from step 3, with packages, plugins, permissions and variables
- the doctor, prebuild and launch results for both platforms
- whether a new native build is required before the next over-the-air update, and the runtime version it will have
