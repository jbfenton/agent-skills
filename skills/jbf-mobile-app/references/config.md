# Configuration

## App config

Use `app.config.ts` when values depend on the environment (bundle identifiers per build variant, API URLs); `app.json` otherwise. Keep identity in one place: name, slug, `ios.bundleIdentifier`, `android.package`, scheme, version, icons and splash.

Build variants (development, preview, production) that install side by side get different identifiers and names, chosen from an environment variable set per EAS profile.

## Environment variables

- Variables prefixed `EXPO_PUBLIC_` are inlined into the JavaScript bundle and readable by anyone who has the app. Read them as `process.env.EXPO_PUBLIC_API_URL` (dot notation; destructuring isn't inlined).
- Never put secrets in them: private API keys, signing keys, service credentials. Calls that need a secret go through the app's server, which holds the key.
- Local values live in `.env` files (git-ignored); build-time values for EAS live in EAS environment variables per environment.
- Values used by the app config at build time (not by the running app) don't need the prefix.

## Fonts

Load custom fonts at build time with the `expo-font` config plugin, so they're part of the native app and render on the first frame:

```ts
plugins: [['expo-font', { fonts: ['./assets/fonts/Inter-Regular.ttf', './assets/fonts/Inter-SemiBold.ttf'] }]]
```

The name a font is referred to by differs: iOS uses the font's internal name, Android the file name. Name each file after the font's internal name (`Inter-SemiBold.ttf` for `Inter-SemiBold`) so one `fontFamily` value works on both, put those names in the theme, and check text renders in the custom font on both platforms. Runtime loading with `useFonts` is for fonts downloaded later.

## Icons and splash

- One 1024×1024 icon source; Android adaptive icon foreground, background and monochrome layers; a dark variant where the platform supports it.
- The splash screen through the `expo-splash-screen` plugin, with light and dark backgrounds from the theme, hidden once the first screen's data and session are ready.

## Monorepos

- Native dependencies (anything with iOS or Android code) are installed in the app package, not only in a shared package, so autolinking finds them.
- One version of each native library across the whole repo. Two versions of a native module crash at runtime or fail to build; use the package manager's overrides or resolutions to pin one.
- Shared packages list React, React Native and native libraries as peer dependencies.
- Recent SDKs configure Metro for monorepos automatically; check before adding custom Metro config.

## Design system imports

Import third-party UI pieces (icon sets, bottom sheets, menus) through the project's own components in `src/components`, so swapping a library is one change and screens never depend on it directly.
