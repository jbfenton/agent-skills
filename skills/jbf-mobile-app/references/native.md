# Native capabilities

## Choosing a library

In order of preference:

1. An Expo SDK module (`expo-camera`, `expo-notifications`, `expo-location`, and so on): versioned with the SDK and configured by its own config plugin.
2. A community library that lists New Architecture support and ships a config plugin. Check its README and the React Native Directory before installing.
3. Writing a local Expo module (`npx create-expo-module --local`) in Swift and Kotlin, when no library fits. Ask the user first: it adds native code to maintain.

Install with `npx expo install <package>`. Libraries with native code need a new development build; Expo Go won't load them.

## Config plugins

Config plugins edit the native projects during prebuild: permissions, entitlements, Gradle and Podfile settings, manifest entries. Every native change goes through one.

```ts
// app.config.ts
plugins: [
  ['expo-camera', { cameraPermission: 'Scan receipts to attach them to an expense.' }],
  'expo-secure-store',
  './plugins/with-custom-gradle-setting',
]
```

- Use the library's plugin with its options first. Write a local plugin in `plugins/` only for settings no plugin covers.
- Never hand-edit `ios/` or `android/` in a prebuild project: the next `npx expo prebuild --clean` erases it. In projects that commit native folders, make the edit there and say so in the reply.

## Permissions

- Ask at the moment the feature is used, after the screen explains why, never on launch.
- Every permission has reason text that says what the user gets ("Scan receipts to attach them to an expense"), set through the plugin options or `ios.infoPlist`.
- Handle every answer: granted, denied (show how to enable it in settings with `Linking.openSettings()`), and partial access to photos (iOS limited access, and Android 14's selected photos).
- Request only the permissions the app uses; remove ones a library adds by default but the app doesn't need (`android.blockedPermissions`).

## Notifications

- Push needs a development build, credentials set up through EAS, and on Android a notification channel.
- Register the token after sign-in, send it to the server, and refresh it when it changes.
- Test receiving in the foreground, background and with the app closed, and tapping a notification opening the right screen through the router.

## Proving it

After adding a capability: `npx expo-doctor`, a clean prebuild, a development build on both platforms, the permission prompt with its text on both, and the feature working on a simulator or a device (the camera needs a real device; the iOS simulator receives push notifications on Apple silicon Macs, and the Android emulator does with a Google Play image).
