# Accessibility

The same goals as the web (`jbf-ui-audit`'s `wcag.md` applies to native apps too), with React Native's props instead of HTML and ARIA.

## Names, roles and states

- Every interactive element has `accessibilityLabel` when its visible text doesn't describe it (icon buttons, images that act as buttons). Labels say what it does ("Delete invoice 1042"), without the role ("button") which the screen reader adds.
- `accessibilityRole`: `button`, `link`, `header`, `switch`, `checkbox`, `tab`, `search`, `adjustable`, `image`, and so on. Screen titles and section titles get `header`.
- `accessibilityState` for `selected`, `checked`, `disabled`, `expanded`, `busy`, kept in sync with the UI.
- `accessibilityHint` only when the result of an action isn't obvious from its label.
- Decorative images and icons: `accessible={false}` or `importantForAccessibility="no"` (Android), and no label.

## Grouping and order

- A row with several texts that read as one item (name, price, status) is one element: `accessible` on the container with a combined label, and its own actions exposed through `accessibilityActions` or as separate buttons.
- Reading order follows the layout order in the tree. Fix the structure rather than relying on absolute positioning.
- Custom actions (`accessibilityActions` and `onAccessibilityAction`) give screen reader users the swipe actions, long-press menus and drag handles they can't perform.

## Announcements and focus

- Changes that happen without navigation (saved, error, item added) are announced with `AccessibilityInfo.announceForAccessibility`, or marked with `accessibilityLiveRegion="polite"` on Android.
- After opening a modal or sheet, focus goes into it; after closing, back to the trigger. Native modals and sheets do this; custom ones need `AccessibilityInfo.setAccessibilityFocus`.
- Modals mark the content behind them as hidden from the screen reader (`accessibilityViewIsModal` on iOS, `importantForAccessibility="no-hide-descendants"` on Android).

## Sizes and settings

- Touch targets: 44×44pt (iOS) and 48×48dp (Android). Grow small icons' targets with `hitSlop` or padding.
- Text scales with the system setting (`styling.md`); every screen works at the largest setting.
- Contrast: 4.5:1 for text, 3:1 for icons and control borders, in both themes (computed from the theme, `jbf-ui-tokens`' `react-native.md`).
- Reduce motion and bold text settings are respected (`AccessibilityInfo` reads them).
