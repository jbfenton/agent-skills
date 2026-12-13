# Themes

A theme is one block of role overrides. Primitives and component tokens stay the same; only the roles point somewhere else. One block per theme keeps dark mode, brands and contrast modes in one place each, instead of a `dark:` variant on every element.

## Selecting a theme

Put the light roles on `:root` and each other theme on an attribute or class on `<html>`:

```css
:root {
  color-scheme: light;
  --color-surface: var(--gray-50);
  --color-fg: var(--gray-900);
}

[data-theme="dark"] {
  color-scheme: dark;
  --color-surface: var(--gray-950);
  --color-fg: var(--gray-100);
}
```

When the product follows the system setting and offers no override, a media query alone is enough:

```css
@media (prefers-color-scheme: dark) {
  :root { color-scheme: dark; /* dark roles */ }
}
```

When it offers an override (light, dark, system), store the user's choice, resolve "system" with `matchMedia('(prefers-color-scheme: dark)')`, listen for changes to that query, and set `data-theme` on `<html>`. Use whatever attribute or class the project already uses; shadcn projects use the `dark` class.

`color-scheme` makes native controls, scrollbars and form fields match the theme. Set it in each theme block.

## First paint on server-rendered pages

The server doesn't know the user's stored choice, so the page can paint in the wrong theme and then flip. Add a small inline script in `<head>`, before any stylesheet paints, that reads the stored choice (or the media query), and sets `data-theme` and `color-scheme` on `<html>`. Mark `<html>` so the framework accepts the attribute differing between server and client (`suppressHydrationWarning` in React). Use the project's theme library instead when it has one, such as `next-themes`.

## Reduced motion

```css
@media (prefers-reduced-motion: reduce) {
  :root {
    --duration-fast: 1ms;
    --duration-base: 1ms;
    --duration-slow: 1ms;
  }
}
```

This works when every transition and animation reads the duration tokens, which step 6 makes sure of. Every transition becomes instant. If a fade carries meaning (a toast appearing) and should survive, give it its own duration token that this block leaves alone, and make sure that transition changes opacity only, with no movement.

## Forced colors and high contrast

- **Forced colors** (Windows high-contrast modes) replace your colors with the user's system colors. Make every boundary that color alone shows visible by other means: give buttons, inputs and cards a real border (it can be `transparent` normally; forced colors make it visible), and keep focus rings as outlines rather than box-shadows. Use system color keywords (`CanvasText`, `ButtonText`, `Highlight`) inside `@media (forced-colors: active)` where a boundary still disappears.
- **`prefers-contrast: more`**: optionally a role-override block that strengthens `fg-muted`, `border` and `focus-ring`.

## More than one brand

Each brand is another role block over shared primitives (adding the brand's own ramps as primitives), selected with `data-brand`. Light and dark combine with it: `[data-brand="b"][data-theme="dark"]`. Keep the role list identical across brands, so components never know which brand they're in.

## Checking themes

Each theme gets its own row in the contrast matrix (`checks.md`) and its own captures. A theme is finished when every pair passes in it, not when it looks right in one screenshot.
