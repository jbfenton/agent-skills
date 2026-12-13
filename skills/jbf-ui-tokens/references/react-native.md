# Tokens in React Native

React Native has no CSS custom properties. The same three layers (primitives, roles, themes) live in TypeScript, and components read roles from a hook. Layer and naming rules from `layers.md` apply unchanged.

## The theme object

```ts
// theme/primitives.ts: raw values, never imported by components
export const palette = {
  neutral: { 0: '#ffffff', 50: '#f6f7f9', 900: '#14161a', 950: '#0b0c0e' },
  brand: { 500: '#3d5afe', 600: '#2f47d9' },
} as const;

export const space = { 1: 4, 2: 8, 3: 12, 4: 16, 6: 24, 8: 32 } as const;
export const radius = { sm: 6, md: 10, lg: 16, full: 999 } as const;
export const duration = { fast: 120, base: 200, slow: 320 } as const;

// theme/roles.ts: one object per theme, same keys in each
const light = {
  bg: palette.neutral[0], surface: palette.neutral[50], fg: palette.neutral[950],
  'fg-muted': '#5b616e', accent: palette.brand[600], 'focus-ring': palette.brand[500],
};
const dark: typeof light = {
  bg: palette.neutral[950], surface: palette.neutral[900], fg: palette.neutral[0],
  'fg-muted': '#a3a9b5', accent: palette.brand[500], 'focus-ring': palette.brand[500],
};
export const themes = { light, dark };
export type Roles = typeof light;
```

- Typing the dark theme as `typeof light` makes a missing role a compile error.
- Use hex or `rgb()` values. React Native's color parser doesn't take every CSS color format; check the installed version's docs before using `oklch()`.
- Space, radius and type sizes are unitless numbers: density-independent points on iOS, dp on Android.

## Reading the theme

```ts
import { useColorScheme } from 'react-native';
export function useTheme() {
  const scheme = useColorScheme();          // 'light' | 'dark' | null
  const colors = themes[scheme === 'dark' ? 'dark' : 'light'];
  return { colors, space, radius, duration };
}
```

When the app lets users pick a theme in settings, keep the choice in a provider and fall back to `useColorScheme()` for "system". Set `userInterfaceStyle: "automatic"` in the app config so the system setting reaches the app.

Build styles from the theme inside the component, or with a small `makeStyles(theme => StyleSheet.create(...))` helper memoized per theme. Raw values never appear in component styles.

## Type

- Map the type scale to `fontSize`, `lineHeight` (an absolute number in React Native, not a ratio) and `fontFamily`.
- Text scales with the user's font size setting by default. Keep it on; cap it per text style with `maxFontSizeMultiplier` only where layout truly can't grow (tab labels, badges).
- Custom fonts are loaded through the `expo-font` config plugin so they're in the native build (`jbf-mobile-app`'s `config.md`).

## NativeWind

When the project uses NativeWind (Tailwind classes in React Native), tokens go into its Tailwind theme as on the web (`tailwind.md`), with CSS variables for the roles and a `dark:` variant or variable swap per theme. Check the installed NativeWind version's docs for how it reads CSS variables before wiring roles.

## Platform colors

iOS and Android have system colors that follow the user's settings (`PlatformColor('label')`, `PlatformColor('?attr/colorPrimary')`). Use them only for surfaces that should look like the system (settings screens, grouped lists), mapped to roles in the theme object so components still ask for a role.

## Checks

The checks in `checks.md` apply with these changes: contrast is computed from the theme object's values for each theme, the "hardcoded values" search also covers numbers in `StyleSheet.create` and inline style objects, and renders are captured on a simulator and emulator in each theme (`jbf-mobile-ui`'s `checks.md`).
