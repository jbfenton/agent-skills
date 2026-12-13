# The walks

Run every walk on every page and state in scope. Record what you did and what happened; a walk with no notes didn't happen.

## 1. Keyboard and focus

Put the mouse aside. From the address bar, press Tab through the whole page, then Shift+Tab back.

Record the focus order as a numbered list of the elements reached. Check:

- **Reach:** every control a mouse user can use is reached, and nothing that isn't interactive is (2.1.1).
- **Skip link:** the first Tab stop on pages with repeated navigation skips to the main content, and works (2.4.1).
- **Order:** the order follows the reading order and the layout's logic (2.4.3). No positive `tabindex`.
- **Visible focus:** every stop shows a clear focus indicator, not clipped by `overflow: hidden` and not the same as hover (2.4.7). It has 3:1 contrast against what's around it.
- **Not hidden:** the focused element is never fully covered by a sticky header, footer, cookie banner or chat widget (2.4.11).
- **Operation:** each control works with its keys: Enter for links and buttons, Space for buttons and checkboxes, arrows inside radio groups, menus, tabs and listboxes, Escape to close overlays. Compare custom widgets against `widgets.md`.
- **No traps:** focus can always leave a component with Tab or Escape (2.1.2). Dialogs keep focus inside while open, and return it to the trigger on close.
- **No surprises:** focusing or changing a control doesn't navigate, submit or move focus unexpectedly (3.2.1, 3.2.2).
- **Hidden things:** closed menus, off-screen drawers and collapsed panels are not reachable. Run this to find focusable elements that aren't visible:

  ```js
  [...document.querySelectorAll('a[href], button, input, select, textarea, [tabindex]:not([tabindex="-1"])')]
    .filter(el => el.tabIndex >= 0 && !el.disabled && !el.closest('[inert]') && !el.checkVisibility({ visibilityProperty: true, opacityProperty: true }))
    .map(el => el.outerHTML.slice(0, 80))
  ```

  Swap the filter for `el.closest('[aria-hidden="true"]')` to find focusable elements hidden from screen readers, which is a failure of its own. Panels moved off-screen with `transform` pass both checks, so also watch during the Tab walk for focus that disappears from view.

## 2. The accessibility tree

Open the browser's accessibility tree (DevTools Accessibility pane, or the browser tool's accessibility snapshot). For each interactive element and landmark, check:

- **Role** matches what it does: a button that navigates is a link, a clickable `div` has no role at all.
- **Name** exists, makes sense out of context, and contains the visible label (2.5.3). Repeated controls ("Edit" per row) include the item they act on.
- **State** is exposed and current: `expanded`, `selected`, `checked`, `pressed`, `current`, `invalid`, `disabled`.
- **Structure:** one `main`, a `nav` for navigation, a `header` and `footer`; headings that outline the page, with one `h1` and no skipped levels used for styling (1.3.1, 2.4.6). Text that looks like a heading is one.
- **Images:** meaningful images have a name that says what they show or do; decorative ones are hidden (`alt=""`, `aria-hidden`) (1.1.1).
- **Page:** a unique, descriptive `<title>` per page (2.4.2) and a correct `lang` on `<html>` (3.1.1), plus `lang` on passages in another language (3.1.2). In single-page apps, the title changes on navigation.

## 3. Zoom, reflow and text spacing

- At 1280px wide and 200% zoom, everything is readable and works without sideways scrolling (1.4.4).
- At 320px wide, content reflows into one column with no sideways scrolling, except for tables, maps and code that need two dimensions (1.4.10).
- With the text-spacing override (line height 1.5, letter spacing 0.12em, word spacing 0.16em, paragraph spacing 2em), no text is clipped or overlaps (1.4.12). `jbf-ui-layout`'s `checks.md` has the snippet.
- Zoom isn't blocked by the viewport meta tag.

## 4. Contrast and color

Measure, from computed colors. This returns the ratio for an element's text against the nearest ancestor with an opaque background:

```js
((el) => {
  const rgb = c => c.match(/[\d.]+/g).map(Number);
  const lum = ([r, g, b]) => [r, g, b].map(v => { v /= 255; return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; })
    .reduce((s, v, i) => s + v * [0.2126, 0.7152, 0.0722][i], 0);
  let bg = el;
  while (bg && (rgb(getComputedStyle(bg).backgroundColor)[3] ?? 1) < 1) bg = bg.parentElement;
  const [a, b] = [lum(rgb(getComputedStyle(el).color)), lum(rgb(bg ? getComputedStyle(bg).backgroundColor : 'rgb(255, 255, 255)'))];   // no opaque ancestor: the canvas is white
  return ((Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)).toFixed(2);
})(document.querySelector('.price'))
```

It ignores semi-transparent text, background images and gradients; measure those from a capture with a color picker. Colors in `oklch()` or `color()` may come back in that format; convert them to sRGB first.


- text: 4.5:1, or 3:1 for large text (24px, or 18.66px bold, and up) (1.4.3)
- input borders, focus indicators, icons that carry meaning, chart lines and the parts of a control needed to see its state: 3:1 against what they sit on (1.4.11)
- text over images or gradients: measure at the worst point behind the text

Then check that color is never the only signal: links in body text have an underline or another non-color cue, errors have text or an icon, chart series have labels or patterns, required fields say so (1.4.1).

Check each theme, and forced-colors mode (Windows High Contrast, emulated in Chromium DevTools): controls and focus stay visible.

## 5. Forms and errors

Fill in each form, then submit it empty and with wrong values.

- Every field has a visible label tied to it; instructions and format hints are visible, not only in placeholders (3.3.2).
- Personal data fields have the right `autocomplete` value (1.3.5).
- Errors say which field and how to fix it, in text next to the field, connected with `aria-describedby`, and the field gets `aria-invalid` (3.3.1, 3.3.3).
- On submit, focus moves to the first invalid field or to an error summary that links to each field.
- The user isn't asked to re-enter information they already gave in the same flow (3.3.7).
- Sign-in doesn't depend on remembering or transcribing: paste and password managers work, and any text-transcription test has another way through. Picking out objects in images is allowed at AA (3.3.8).
- Legal, financial or data-deleting submissions can be reviewed, corrected or undone (3.3.4).

## 6. Announcements and dynamic content

Trigger every change that happens without a page load: toasts, inline validation, result counts, loading and saved states, items added to a cart.

- Status messages are in a live region that existed before the message appeared, with `role="status"` for information and `role="alert"` for errors (4.1.3). Check in the tree that the region and its text exist.
- Content that appears on hover or focus (tooltips, previews) can be dismissed with Escape, can be hovered without disappearing, and stays until dismissed (1.4.13).
- Single-page navigation moves focus to the new page's heading or main region, or announces the new page.

## 7. Motion, time and media

- With `prefers-reduced-motion: reduce` emulated, large movement stops (`jbf-ui-motion` owns the fix).
- Anything that moves, blinks or auto-updates for more than 5 seconds can be paused, stopped or hidden (2.2.2). Nothing flashes more than three times a second (2.3.1).
- Time limits can be turned off, adjusted or extended (2.2.1).
- Video has captions; audio has a transcript; video with important visual-only information has audio description or a text alternative (1.2.x). Autoplaying audio can be stopped (1.4.2).

## 8. Pointer and touch

- Targets are at least 24×24px or spaced so a 24px circle on each doesn't overlap another target (2.5.8).
- Anything done by dragging also works with single clicks (2.5.7). Path or multi-finger gestures have a single-pointer alternative (2.5.1).
- Actions fire on release, not press, so a slip can be cancelled (2.5.2).
