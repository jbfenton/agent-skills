# Setting up an app

## Expo by default

For a new app, recommend Expo: file-based routing, config plugins instead of hand-edited native projects, development builds, and EAS for builds and updates. Bare React Native without Expo modules only when the user asks or an existing native app is being extended.

```bash
npx create-expo-app@latest my-app        # current SDK, TypeScript, Expo Router
cd my-app && npx expo install expo-dev-client
```

Check the create-expo-app options for the current templates before choosing one.

## Expo Go vs development builds

- **Expo Go** is a prebuilt app with a fixed set of native modules, for trying things out. It supports only the newest SDK, needs a login, and can't load any library with native code outside its set.
- **A development build** is the app's own native build with `expo-dev-client`: any native library, its own config and permissions, the same JavaScript workflow. Use one for any real app, and from the moment a native library or custom config is added.

## Project structure

```
app/                   # routes (Expo Router): layouts and screens only
src/
  components/          # shared UI, built with jbf-ui-components' contracts
  features/<feature>/  # screens' pieces, hooks and data for one feature
  lib/                 # API client, storage, analytics wrappers
  theme/               # primitives, roles and the useTheme hook
assets/                # images, fonts, icons
app.config.ts          # app config (or app.json)
eas.json               # build profiles
```

- Route files stay thin: they render a screen component from `src/features`.
- Wrap third-party services (analytics, storage, crash reporting) in `src/lib`, so screens never import them directly.
- Set the `@/` path alias in `tsconfig.json`; Expo's bundler reads it.

## Baseline packages

Install with `npx expo install` so versions match the SDK, and only when the app needs them:

| Need | Package |
|---|---|
| Safe areas | `react-native-safe-area-context` |
| Animation | `react-native-reanimated` and `react-native-worklets` (Reanimated 4) |
| Gestures | `react-native-gesture-handler` |
| Images | `expo-image` |
| Lists | `@shopify/flash-list` |
| Server data | `@tanstack/react-query` (`jbf-ui-data`'s `client-data.md`) |
| Secure storage | `expo-secure-store` for tokens; never `AsyncStorage` for secrets |

## Offline and app state

- Persist the data library's cache (React Query's persister) when the app should open with the last data shown.
- Writes made offline go into a queue that replays when connectivity returns, with conflict handling decided per feature. Ask the user what should happen to conflicting edits before building one.
- Refetch on app foreground (`AppState`) and on reconnect (`@react-native-community/netinfo`, or the data library's online manager).
