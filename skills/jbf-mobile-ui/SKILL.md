---
name: jbf-mobile-ui
description: Builds React Native and Expo screens that feel native on iOS and Android, with native navigation, virtualized lists, UI-thread animation and gestures, platform conventions, safe areas, keyboard and font scaling, then checks them on an iOS simulator and an Android emulator. Use when building or changing a React Native screen, list, navigation flow, sheet, menu, gesture or animation, or when a mobile screen feels janky, looks wrong on one platform, or breaks at large text sizes.
---

# Mobile UI

A screen is **native** when it uses the platform's own navigation, lists, menus, sheets and gestures, moves on the UI thread, and behaves the way each platform's users expect. Plan the screen, build it from native pieces, then see it on both platforms.

**The project wins.** Use its navigation library, styling approach, list, animation and gesture libraries, theme, and existing screens. The look comes from `jbf-ui-direction`, values from the theme (`jbf-ui-tokens`' `react-native.md`), component contracts from `jbf-ui-components`, server data from `jbf-ui-data`'s `client-data.md`.

## 1. Find what's already true

Read `package.json` and the app config, and list:

- the Expo SDK and React Native versions (React Native runs only on the New Architecture from 0.82)
- Expo Router or React Navigation, and which navigators are in use
- styling: `StyleSheet` over a theme, NativeWind, or another library
- the list (FlashList, LegendList, FlatList), animation (Reanimated, and its major version) and gesture (Gesture Handler, and its major version) libraries
- the screens and components nearest to the request

When a library's installed version is newer than these references describe, its docs in `node_modules` or on its site win. This step is done when the versions and libraries are listed.

## 2. Plan the screen

Write down:

- **Place:** stack screen, tab, modal or sheet, and its header (title, large title on iOS, actions, back)
- **Content:** what scrolls, the list and its item types, empty, loading, error and offline states
- **Input:** text fields and the keyboard, gestures, and every action's tap target
- **Motion:** a short motion plan with `jbf-ui-motion`'s purpose rules: one row per animation
- **Platform differences:** each place iOS and Android should behave differently, from `references/platform.md`

This step is done when every item has an answer.

## 3. Build

Read the reference for each part the screen uses:

| Part | Reference |
|---|---|
| Navigators, headers, modals, sheets, tabs | `references/navigation.md` |
| Any list longer than a handful of items | `references/lists.md` |
| Animation and gestures | `references/motion.md` |
| Styles, safe areas, keyboard, images, dark mode | `references/styling.md` |
| Platform conventions | `references/platform.md` |
| Labels, roles, focus, font scaling | `references/accessibility.md` |

Every value comes from the theme. Every interactive element has an accessible name (its visible text, or `accessibilityLabel`) and a target of at least 44pt on iOS and 48dp on Android.

## 4. Check

Follow `references/checks.md` on an iOS simulator and an Android emulator:

- capture every state on a small and a large device, in light and dark, into `.design-review/mobile/`
- capture at the largest font size, and with the keyboard open on every screen with inputs
- walk the screen with VoiceOver and TalkBack, or the accessibility inspectors
- scroll long lists and run the gestures with the performance monitor on

If either the iOS simulator (it needs macOS and Xcode) or the Android emulator is missing, stop and tell the user which platform can't be checked yet. Ask whether to set it up or finish unverified. Tell the user to add `.design-review/` to `.gitignore`.

Fix what fails and check again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the versions and libraries from step 1
- the screen plan, including the platform differences and why
- the capture paths for both platforms, every state, both themes, the largest font size and the keyboard
- the screen reader result and the scroll and gesture performance result

A run without captures from both platforms isn't finished.
