# Routing with Expo Router

The `app/` folder is the route tree. Files are screens, `_layout.tsx` files are navigators, and folders in parentheses are groups that don't add to the URL.

```
app/
  _layout.tsx              # root Stack, providers
  (auth)/sign-in.tsx
  (app)/_layout.tsx        # tabs
  (app)/index.tsx          # home tab
  (app)/orders/index.tsx
  (app)/orders/[id].tsx    # /orders/123
  settings.tsx             # a modal for signed-in users
  +not-found.tsx
```

## Layouts

- The root layout holds providers (theme, query client, safe areas, gestures) and the root `Stack`.
- Each group's layout picks its navigator: `Stack`, native tabs (`jbf-mobile-ui`'s `navigation.md`), or a drawer.
- Screen options live in the layout (`<Stack.Screen name="settings" options={{ presentation: 'modal' }} />`) or in the screen itself.

## Auth gates

Use protected routes: the router decides which routes exist from the auth state, instead of redirecting inside screens.

```tsx
<Stack>
  <Stack.Protected guard={isSignedIn}>
    <Stack.Screen name="(app)" />
    <Stack.Screen name="settings" options={{ presentation: 'modal' }} />
  </Stack.Protected>
  <Stack.Protected guard={!isSignedIn}>
    <Stack.Screen name="(auth)/sign-in" />
  </Stack.Protected>
</Stack>
```

- A route outside every `Protected` group is always reachable, signed in or not. List each route under the guard it needs; only public screens (`+not-found`, legal pages) sit outside.
- `Tabs.Protected` works the same way inside tabs. SDK 58 adds a `redirectTo` option; check the installed version.
- Keep the splash screen up (`expo-splash-screen`) until the stored session is read, so signed-in users never see the sign-in screen flash.
- Store session tokens in `expo-secure-store`.

## Typed routes

Turn on typed routes (`experiments.typedRoutes` in the app config, or the default in recent SDKs; check). `href` values and `router.push` paths are then checked at compile time. Read params with `useLocalSearchParams<{ id: string }>()` and validate them: a deep link can carry anything.

## Deep and universal links

- Set `scheme` in the app config for `myapp://` links. Every route is then reachable by its path.
- Universal links (iOS) and App Links (Android) need the domain's association files (`apple-app-site-association`, `assetlinks.json`) served by the website and the `associatedDomains` and `intentFilters` config. Plan the website change with the user.
- Test each link from a cold start and from the background: `npx uri-scheme open "myapp://orders/123" --ios` and `--android`.
- Links to signed-in screens while signed out land on sign-in, then continue to the target after sign-in. The guard doesn't remember the target: save the incoming path (from `useURL` or the linking event) before sign-in and `router.replace` to it afterwards, validating it as above.

## React Navigation projects

When the project uses React Navigation directly, keep it: a `linking` config maps paths to screens, auth gates are conditional screens in the navigator, and the param list types are kept current.
