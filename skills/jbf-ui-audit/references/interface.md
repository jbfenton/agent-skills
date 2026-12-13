# Interface rules

Details outside WCAG that decide whether a UI feels solid. Findings from this file name the rule ("Interface: forms, autocomplete") instead of a criterion, and are usually moderate or minor unless they block a task. Copy style is `jbf-ui-direction`'s `copy.md`; speed is `jbf-ui-performance`.

## Forms

- Inputs have a meaningful `name`, the right `type` (`email`, `tel`, `url`, `number` only for real quantities) and `inputmode` for numeric codes.
- `autocomplete` is set on every field it applies to, including `one-time-code`, `new-password` and `current-password`.
- Paste always works.
- Spellcheck is off for emails, usernames, codes and identifiers (`spellcheck="false"`).
- A checkbox or radio and its label form one click target with no dead gap between them.
- The submit button stays enabled until the request starts, then shows a pending state and blocks double submission. Validation explains what's missing instead of a disabled button that never says why.
- Placeholders show an example of the format, never the label or the instructions.
- Leaving a page with unsaved changes asks first.

## Focus

- Focus styles use `:focus-visible`, so a mouse click doesn't show the ring and keyboard focus always does.
- Compound controls (an input with an attached button) show focus around the group with `:focus-within` when that reads better.
- After an action that removes the focused element (deleting a row, closing a panel), focus moves to a sensible neighbour, never to the top of the page.
- Autofocus only on a page whose single job is that field (search, sign-in), and not on touch devices where it pops the keyboard.

## Touch and pointer

- Hover effects sit inside `@media (hover: hover)`.
- Modals, drawers and sheets use `overscroll-behavior: contain`, so scrolling them doesn't scroll the page behind.
- During drag, text selection is off and the dragged item can't be clicked through.
- Swipe, drag and pinch actions also have a button.

## Content handling

- Every text container survives long content: a 60-character word, a 200-character name, numbers with many digits. It wraps, truncates with the full value reachable (title, tooltip or detail), or clamps lines.
- Empty values and empty lists render a designed empty state, never a blank box, "undefined", "NaN" or "null".
- Numbers in tables, prices and counters that change use tabular figures (`font-variant-numeric: tabular-nums`).

## Images and media

- Images have `width` and `height` (or a fixed `aspect-ratio`) so the page doesn't jump as they load.
- Images below the first screen load lazily; the main image on the first screen doesn't.
- Short decorative loops are muted video with `playsinline`, not GIFs, and they stop under reduced motion.

## Navigation and state

- Navigation uses links (`<a href>` or the framework's `Link`), so open-in-new-tab, middle-click and copy-link work.
- State a user would share or come back to lives in the URL: filters, sort, tabs, pagination, the open item. (`jbf-ui-data`'s `placement.md` owns the choice.)
- Destructive actions have an undo window or a confirmation that names what will be lost.
- Browser back returns to the previous view and its scroll position.

## Theming

- Dark themes set `color-scheme: dark`, so scrollbars, form controls and the default background match.
- `<meta name="theme-color">` matches the page background in each theme.
- The page doesn't flash the wrong theme on load (`jbf-ui-tokens`' `theming.md`).
- Native `<select>` and its options are readable in every theme, including Windows dark mode.

## Locale

- Dates, times, numbers and currencies are formatted with `Intl` (or the project's i18n library) for the user's locale, never by hand-built strings.
- Language comes from the user's settings or browser languages, not their IP address.
- Brand names, code and identifiers that shouldn't be machine-translated carry `translate="no"`.
- Text is never baked into images.

## Hydration (server-rendered React)

- Controlled inputs have an `onChange`; inputs that don't need control use `defaultValue`.
- Dates, times, random values and anything read from `window` render the same on server and client, or render after mount. `suppressHydrationWarning` only on the one element that legitimately differs (a timestamp, the theme attribute).
- The browser console shows no hydration warnings on any page in scope.

## Safe areas and layout

- Content drawn to the screen edges keeps controls clear of notches and home indicators (`jbf-ui-layout`'s `fluid.md`).
- No sideways scrollbar appears from content that overflows by a few pixels.
