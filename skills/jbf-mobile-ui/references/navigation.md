# Navigation

Native navigators use the platform's own view controllers and fragments: real back gestures, native headers and transitions, and screen reader support that matches the system. Use them unless the project already chose otherwise for a reason.

## Expo Router (file-based)

- **Stacks:** `Stack` from `expo-router` uses the native stack. Configure each screen with `<Stack.Screen options={...} />` inside it, or in the layout.
- **Tabs:** native tabs from `expo-router/native-tabs` (SDK 58 and later; SDK 54–57 used `expo-router/unstable-native-tabs`):

  ```tsx
  import { NativeTabs } from 'expo-router/native-tabs';
  // app/(app)/_layout.tsx: one Trigger per tab route
  export default function AppTabs() {
    return (
      <NativeTabs>
        <NativeTabs.Trigger name="orders">
          <NativeTabs.Trigger.Icon sf="shippingbox" md="inventory_2" />
          <NativeTabs.Trigger.Label>Orders</NativeTabs.Trigger.Label>
        </NativeTabs.Trigger>
      </NativeTabs>
    );
  }
  ```

  Check the icon props against the installed version's docs. The JavaScript `Tabs` remains for tab bars that need custom content the native bar can't hold.
- **Modals and sheets:** a screen with `presentation: 'modal'` or `'formSheet'` in its options. Sheets take `sheetAllowedDetents` and `sheetGrabberVisible`; check the installed version for the exact option names.
- **Route structure, auth gates and deep links** belong to `jbf-mobile-app`'s `routing.md`.

## React Navigation

- Stacks: `createNativeStackNavigator` from `@react-navigation/native-stack`, not `@react-navigation/stack`, which animates in JavaScript.
- Tabs: a native bottom tab navigator when the project has one (`react-native-bottom-tabs`); otherwise `@react-navigation/bottom-tabs`.
- Type the param list for every navigator so `navigate` calls are checked.

## Headers

- Use the native header and its options (`title`, `headerLargeTitle` on iOS, `headerRight`, `headerSearchBarOptions`) before a custom header component.
- Screens under a translucent or large-title header use a `ScrollView` or list with `contentInsetAdjustmentBehavior="automatic"`, so content starts below the header and scrolls under it.
- Header buttons are small: give them `hitSlop` or a 44pt box.

## Transitions

- Keep the platform's default push and modal transitions. Custom transitions need a purpose under `jbf-ui-motion`'s rules.
- Shared-element transitions between screens: check the installed Reanimated version's docs for support before planning one; fall back to the default push.

## Behaviour to verify

- Android back closes the topmost thing first: a menu, a sheet, a modal, then the screen.
- A screen with unsaved changes intercepts back (`usePreventRemove` in React Navigation, or the router's equivalent) and asks.
- Tapping the active tab scrolls its list to the top.
- Every screen's title is set, so the screen reader announces where the user arrived.
