# Checks

Run every check on an iOS simulator and an Android emulator with the app's development build. Captures go in `.design-review/mobile/<screen>/`, named `<platform>-<device>-<state>-<theme>.png`.

## Devices

| Platform | Small | Large |
|---|---|---|
| iOS | The smallest current iPhone the project supports (or an SE-size device) | The largest Pro Max |
| Android | A small phone (about 360dp wide) | A large phone, plus a tablet or foldable if the app supports them |

List devices with `xcrun simctl list devices available` and `emulator -list-avds`. If the user names target devices, use those. When more than one simulator or emulator is running, target each by its ID: the simulator's UDID in place of `booted`, and `adb -s <serial>` (from `adb devices`).

## Captures

```bash
# iOS
xcrun simctl io booted screenshot .design-review/mobile/orders/ios-se-list-light.png
xcrun simctl ui booted appearance dark                     # switch theme
xcrun simctl ui booted content_size accessibility-extra-extra-extra-large   # largest text

# Android
adb exec-out screencap -p > .design-review/mobile/orders/android-small-list-light.png
adb shell "cmd uimode night yes"                           # switch theme
adb shell settings put system font_scale 2.0               # large text
```

When the checks are done, put the devices back: `xcrun simctl ui booted appearance light`, `xcrun simctl ui booted content_size large`, `adb shell "cmd uimode night no"` and `font_scale 1.0`.

Capture each state from the screen plan (content, empty, loading, error, offline) in light and dark on both devices, then at the largest text size, then with the keyboard open on every screen with inputs. If the project has Maestro flows, drive the states with them; otherwise navigate by hand or with deep links. Open every capture and look for:

- content under the status bar, notch, home indicator or Android navigation bar
- text clipped, overlapping or truncated at the largest text size
- the focused input or submit button hidden by the keyboard
- colors that didn't follow the theme, and the status bar unreadable in one theme
- the platform differences from the plan actually present (header style, back, menus)

## Screen reader

Turn on VoiceOver (Accessibility Inspector on the simulator, or a device) and TalkBack (on a device, or an emulator image with Google Play or the Android Accessibility Suite installed; plain images don't include it), then move through the screen element by element. Each element reads a sensible label, role and state; the order follows the layout; actions work with double-tap; custom actions are offered; modals keep focus inside. Record what each element announced.

## Performance

Release builds have no developer menu, so measure in two passes. First, on the development build, open the performance monitor from the developer menu for a rough reading of the UI and JS frame rates. Then confirm on a release build (`npx expo run:ios --configuration Release`, `npx expo run:android --variant release`) with the platform tools: on Android, `adb shell dumpsys gfxinfo <package> reset` before the run and `adb shell dumpsys gfxinfo <package>` after it, which reports janky frames; on iOS, Instruments (the Animation Hitches template). In both passes:

- scroll the longest realistic list fast, top to bottom and back: no blank cells, the UI thread stays near the display's frame rate
- run each gesture and animation in the motion plan: no hitches, and it responds when the JS thread is busy (scroll while data loads)
- open and close each modal and sheet

Record the device, build type and what you saw. For deeper profiling, use the React Native DevTools profiler or the platform tools (Instruments, Android Studio profiler).

## Back and navigation

On Android, press back from every state: it closes the topmost sheet or menu first, then the screen. On iOS, swipe back from every pushed screen. Unsaved changes prompt before leaving.
