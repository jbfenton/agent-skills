# Design: React Native skills (`jbf-mobile-ui`, `jbf-mobile-app`)

Status: built in `skills/jbf-mobile-ui/` and `skills/jbf-mobile-app/` (2026-12-14), with a React Native section added to `jbf-ui-tokens` and a React Native column in `jbf-ui-components`' mechanics. Checked against the official docs that day: Expo SDK 58 (React Native 0.88, React 19.3), stable native tabs, `Stack.Protected`, Reanimated 4 with `react-native-worklets`, Gesture Handler 3 hooks, FlashList 2. Reanimated 4's CSS-style API and reduced-motion helper names weren't confirmed, so the skill sends the agent to the installed docs for them.

This covers mobile apps built with React Native and Expo: how screens are built so they feel native on iOS and Android, and how the project around them is set up, extended with native code, and shipped to devices. It proposes **two skills**, `jbf-mobile-ui` and `jbf-mobile-app`. Native SwiftUI and Jetpack Compose apps are out of scope.

## The jobs

### `jbf-mobile-ui`: screens that feel native

When an agent builds or changes a screen, it uses the platform's own navigation, lists, menus, sheets and gestures, keeps animation on the UI thread, follows each platform's conventions where users expect them, and checks the result on an iOS simulator and an Android emulator.

It prevents these failures:

- **Web habits on mobile:** `ScrollView` with mapped children for long lists, hover states, tiny tap targets, text outside `<Text>`, `&&` rendering a stray `0`.
- **JavaScript-driven navigation and UI:** JS stack and tab navigators, hand-built modals and menus, where native ones exist and behave correctly (back gestures, accessibility, haptics).
- **Janky lists and gestures:** list items re-rendering on every scroll, inline objects and callbacks in item props, scroll position in React state, animations running on the JS thread.
- **One platform's look on both:** iOS-only patterns on Android (no back handling, iOS-style headers), or the reverse.
- **Ignored device realities:** notches and home indicators, the keyboard covering inputs, Dynamic Type and font scaling breaking layouts, dark mode.
- **Unchecked screens:** code that compiles but was never seen on a device, on one platform only, at one text size.

### `jbf-mobile-app`: the project around the screens

When an agent starts an app, adds a native capability (camera, notifications, a native SDK), restructures routing, or prepares a build, it uses the Expo workflow the project runs, keeps native configuration reproducible, and gets a working development build.

It prevents these failures:

- **Hand-edited native folders** that the next prebuild overwrites, where a config plugin belongs.
- **Expo Go assumptions:** adding a library with native code and expecting Expo Go to run it.
- **Version drift:** library versions that don't match the Expo SDK, or several versions of one native module in a monorepo.
- **Fragile routing:** deep links, auth gates and typed routes added as an afterthought.
- **Secrets in the bundle:** API keys in `EXPO_PUBLIC_` variables or committed config.
- **Broken updates:** an over-the-air update shipped to a build whose native code doesn't match it.

## Where they sit

The web skills' ideas carry over; their mechanics don't. The new skills point at the web skills for the shared parts and supply the native mechanics.

| Area | Owner |
|---|---|
| The look: direction, palette, type | `jbf-ui-direction`, applied to native screens |
| Tokens and themes | `jbf-ui-tokens`, with a new React Native section (a typed theme object or NativeWind) |
| Component contracts (props, variants, state ownership) | `jbf-ui-components`, with a React Native row in its mechanics table |
| Server data and client caching | `jbf-ui-data` (`client-data.md`, React Query) |
| **Screens, navigation feel, lists, gestures, animation, platform conventions, device checks** | **`jbf-mobile-ui`** |
| **Project setup, routing structure, native modules, config, builds, updates** | **`jbf-mobile-app`** |
| Store submission and CI pipelines | Later infrastructure groups |

## Proposed shape

```
skills/jbf-mobile-ui/
├── SKILL.md
└── references/
    ├── platform.md     # iOS and Android conventions that matter: navigation and back, headers, sheets, menus, haptics, typography, touch targets
    ├── navigation.md   # native stack and tabs, modals and sheets, headers, large titles, transitions (Expo Router and React Navigation)
    ├── lists.md        # FlashList or LegendList, item rendering, stable props, images in lists, scroll position
    ├── motion.md       # Reanimated and Gesture Handler: UI-thread animation, gestures, layout animations, reduced motion
    ├── styling.md      # StyleSheet or NativeWind on tokens, safe areas, keyboard, dark mode, font scaling, images
    ├── accessibility.md # labels, roles, states, focus order, announcements, Dynamic Type and font scale, screen reader checks
    └── checks.md       # simulator and emulator captures, devices and sizes, largest text, dark mode, screen readers, performance
skills/jbf-mobile-app/
├── SKILL.md
└── references/
    ├── setup.md        # Expo project setup, development builds vs Expo Go, project structure, TypeScript paths
    ├── routing.md      # Expo Router structure: groups, layouts, auth gates, typed routes, deep and universal links
    ├── native.md       # adding native libraries, config plugins, prebuild, writing an Expo module, permissions
    ├── config.md       # app config, environment variables and secrets, fonts, icons and splash, monorepo dependency rules
    └── builds.md       # development, preview and production builds with EAS, runtime versions and over-the-air updates
```

### `jbf-mobile-ui` steps

1. **Find what's already true.** The Expo SDK and React Native versions, Expo Router or React Navigation, the styling approach, the list, animation and gesture libraries, the theme and tokens, and existing screens and components to match.
2. **Plan the screen.** Its place in navigation (stack, tab, modal, sheet), its header, what scrolls, the list and its item types, the gestures, the states (loading, empty, error, offline), and where each platform should differ.
3. **Build** with the native pieces: native navigators and menus, a virtualized list, Reanimated for motion, tokens for every value. Follow the references for the parts the screen uses.
4. **Check** on an iOS simulator and an Android emulator: small and large devices, light and dark, the largest text size, the keyboard open, a screen reader pass, and a scroll performance check on long lists. Captures go in `.design-review/mobile/`.

**Done** when both platforms are captured in every state, the large-text and dark captures hold, and the reply lists any platform differences and why.

### `jbf-mobile-app` steps

1. **Find what's already true.** Expo managed with prebuild, bare React Native, or a monorepo; the SDK version; Expo Router or React Navigation; EAS configuration; how native folders are handled (generated or committed).
2. **Classify the request:** new app, add a native capability, routing change, configuration, or build and update.
3. **Plan the change** and what it touches: dependencies (installed with `npx expo install` so versions match the SDK), config plugins, permissions and their user-facing text, environment variables, and whether a new development build is needed.
4. **Build**, then prove it: `npx expo-doctor` passes, the development build compiles and launches on both platforms, and the new capability works on a device or simulator.

**Done** when doctor passes, both platforms launch, and the reply says whether a new native build is required before the next over-the-air update.

## Out of scope

- Native SwiftUI, UIKit, Jetpack Compose and Android Views apps.
- App store submission, store listings, signing setup and CI pipelines (infrastructure groups).
- Mobile web (`jbf-ui-layout` and the other web skills).
- Games and graphics-heavy apps (Skia, 3D).

## Decisions

All taken as recommended on 2026-12-14.

1. **Scope.** React Native and Expo only; native Swift and Kotlin apps out (recommended). React Native reuses the React skills and fits the frontend focus. The alternatives are to add native iOS and Android skills too, or to drop mobile.
2. **How to split.** Two skills: `jbf-mobile-ui` for screens and `jbf-mobile-app` for the project (recommended). They're reached at different moments (building a screen vs adding a native module or preparing a build) and are checked differently. The alternative is one `react-native` skill with both.
3. **Names.** `jbf-mobile-ui` and `jbf-mobile-app`, following the `jbf-<area>-<name>` naming the skills adopted on 2026-12-14, with mobile as its own area.
4. **Expo as the default.** Assume Expo with development builds and prebuild, follow bare React Native when the project is bare, and recommend Expo for new apps (recommended). The alternative is to treat Expo and bare equally.
5. **Platform conventions.** One brand look on both platforms, with each platform's behaviour where users expect it: navigation and back, headers, menus, sheets, haptics, date and time pickers (recommended). The alternatives are one identical design everywhere, or fully separate iOS and Android designs.
6. **Shared web skills.** Point at `jbf-ui-tokens`, `jbf-ui-components`, `jbf-ui-data` and `jbf-ui-motion`'s purpose rules instead of repeating them, and add a short React Native section to `jbf-ui-tokens` and a row to `jbf-ui-components`' mechanics (recommended). The alternative is self-contained native skills that repeat the shared parts.
7. **Styling.** Follow the project. With nothing set up, `StyleSheet` over a typed theme from the tokens; NativeWind when the project uses it or the user asks (recommended). The alternative is NativeWind as the default.
8. **Checking.** Screenshots from the iOS simulator (`xcrun simctl`) and Android emulator (`adb`), plus the accessibility inspector, and Maestro flows when the project has them. With no simulator or emulator available, stop and ask (recommended). The alternative is to accept code-only checks.
9. **Versions.** Target the current Expo SDK on the New Architecture, detect the installed versions, and check Expo Router, Reanimated, Gesture Handler and FlashList facts against their official docs before writing (recommended). The alternative is to write from the sources as they are.
10. **Builds and updates.** Include development builds, EAS build profiles and over-the-air update safety (runtime versions) in `jbf-mobile-app`; leave store submission and CI to infrastructure (recommended). The alternative is to leave builds out entirely.
