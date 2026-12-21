# Styling and device edges

## Styles

- Follow the project: `StyleSheet.create` over the theme (`jbf-ui-tokens`' `react-native.md`), NativeWind classes, or the project's styling library.
- With nothing set up, use `StyleSheet.create` and a `useTheme()` hook. Ask before adding NativeWind or another styling library.
- Hoist static styles to module level; build theme-dependent styles once per theme, not on every render.
- Every value comes from the theme. React Native has no cascade: text color and font must be set on each `Text`, so give the project a `Text` component with variants instead of repeating them.

## Rendering rules

- All text sits inside `<Text>`. A bare string inside a `View` crashes.
- Conditional rendering uses a boolean: `{count > 0 && <Badge />}` or a ternary. `{count && <Badge />}` renders `0` as text, which crashes outside `Text`.
- Shadows: on recent React Native, `boxShadow` works on both platforms; older versions need `shadow*` props on iOS and `elevation` on Android. Prefer the elevation token from the theme.

## Safe areas

- Use `react-native-safe-area-context`: a `SafeAreaProvider` at the root, and `useSafeAreaInsets()` or its `SafeAreaView` in screens.
- Scrolling screens don't wrap the scroll view in a safe area. They let content scroll under the bars and pad the content instead: `contentInsetAdjustmentBehavior="automatic"` under a native header, and `contentContainerStyle={{ paddingBottom: insets.bottom }}`.
- Recent Android draws edge to edge, under the status and navigation bars. Apply insets on Android too, and check both bars on an emulator.
- Native headers and native tabs already handle their own insets; don't add them twice.

## Keyboard

- Every screen with an input is checked with the keyboard open: the focused field and the submit action stay visible.
- Use the project's keyboard library if it has one. Otherwise recommend `react-native-keyboard-controller`: on recent Android the app draws edge to edge, so the soft input mode no longer shrinks the screen and `KeyboardAvoidingView` behaves differently per platform. Without it, use `KeyboardAvoidingView` with `behavior="padding"` on both platforms and confirm on the emulator.
- Long forms scroll, set `keyboardShouldPersistTaps="handled"` so taps on buttons register while the keyboard is open, and move to the next field with `returnKeyType="next"` and `onSubmitEditing`.
- Inputs set `textContentType` (iOS) and `autoComplete` (both) so autofill and password managers work, plus the right `keyboardType` and `autoCapitalize`.

## Images

- `expo-image` with `contentFit`, a placeholder (blurhash or a theme color) and an explicit size or `aspectRatio`.
- Request sizes that match the display size times the pixel ratio, not originals.

## Dark mode

- Colors come from the theme roles for the current scheme; set `userInterfaceStyle: "automatic"` in the app config.
- Status bar content follows the theme (`expo-status-bar` with `style="auto"`).
- Check images and illustrations in both themes; give logos a dark variant when needed.

## Font scaling and size

- Text grows with the user's font size setting. Layouts use flexible heights and wrapping, never fixed heights around text.
- Rows that hold text and an icon stack vertically when text is large (check with `useWindowDimensions().fontScale`).
- `maxFontSizeMultiplier` caps growth only where layout can't grow: tab labels, small badges.
