# Layout checks

Run every check in a real browser against the dev server, and record each result. Captures go in `.design-review/layout/`.

## 1. The width sweep

Resize from 320px to 1920px in steps of 40px or less. At each step, run this in the page and record anything it returns:

```js
(() => {
  const w = document.documentElement.clientWidth;
  const out = [...document.querySelectorAll('body *')].filter(el => {
    const r = el.getBoundingClientRect();
    return r.width > 0 && (r.right > w + 1 || r.left < -1);
  }).map(el => el.tagName.toLowerCase() + (el.className ? '.' + String(el.className).split(' ')[0] : ''));
  return { width: innerWidth, scrollsSideways: document.documentElement.scrollWidth > w, overflowing: out.slice(0, 10) };
})()
```

Some results are expected: elements inside a container that scrolls on purpose (a table wrapper, a carousel), screen-reader-only text positioned off-screen, and content clipped on purpose by an `overflow: hidden` parent. Confirm each listed element is one of these (a scrolling container has `overflow-x: auto`), and that `scrollsSideways` is false.

While sweeping, note every width where the layout visibly changes (a column drops, navigation collapses). These are the **change widths**. Look just before and after each one for:

- text overlapping or clipped
- a single orphaned item on its own row
- columns too narrow to read (under about 20 characters)
- a gap where a region disappeared without its content going somewhere

## 2. Captures

Capture full-page screenshots at 390px, 1440px and each change width, plus 2px either side of each change width. Open every capture.

## 3. Zoom and text size

- At 1280px wide with the browser zoomed to 200%, all content and functions still work without scrolling sideways (WCAG 1.4.4 and 1.4.10; 400% zoom at 1280px equals a 320px viewport, which the sweep already covers).
- Text spacing: apply `* { line-height: 1.5 !important; letter-spacing: 0.12em !important; word-spacing: 0.16em !important; } p { margin-bottom: 2em !important; }` and confirm no text is clipped.

## 4. Landscape phone

At 844×390 (a phone on its side), headers, sticky bars and dialogs leave room to read and act. A sticky header and a bottom bar together must not cover more than about a third of the height.

## 5. Touch targets

At 390px, measure every interactive element:

```js
[...document.querySelectorAll('a, button, input, select, textarea, [role=button], [tabindex]')]
  .map(el => ({ el: el.outerHTML.slice(0, 60), ...el.getBoundingClientRect().toJSON() }))
  .filter(r => r.width > 0 && (r.width < 24 || r.height < 24))
```

Anything listed must either grow to 24px or have enough space around it that a 24px circle centred on it touches no other target (WCAG 2.5.8). Primary touch controls (main actions, navigation, form fields) are 44px tall. Links inside running text are exempt.

## 6. Long and translated content

Replace the content of each region with harder content and look again at 390px and 1440px:

- a title three times as long, and a single word of 40 characters (a URL or an ID)
- numbers with many digits
- German-length labels: about 35% longer than English
- an empty list and a list with one item
- if the product ships right-to-left languages: `dir="rtl"` on `<html>`, checking that the layout mirrors

## 7. Real devices, when possible

Device emulation can't show toolbar behaviour, safe areas or touch. If a real phone or a simulator is available, open the surface there and check the first screen, the toolbars collapsing on scroll, and a form field getting focus.

## Failure catalogue

| Symptom | Usual cause | Fix |
|---|---|---|
| Sideways scroll on phones | A fixed width, `100vw` (which includes the scrollbar), or a long word | `max-inline-size: 100%`, `100%` instead of `100vw`, `overflow-wrap: anywhere` |
| A flex child won't shrink | Its `min-width` defaults to its content width | `min-width: 0` on the child |
| A grid blows out | `1fr` has a content minimum | `minmax(0, 1fr)` |
| Full-height section hides behind toolbars | `100vh` | `min-height: 100svh` or `100dvh` |
| A container-query component has zero width | The container is sized by its content | Give the container a width or `flex: 1` |
| Hover styles stick on touch | Unconditional `:hover` | Wrap in `@media (hover: hover)` |
| Page zooms when an input gets focus | Input text under 16px on iOS | Input text at `1rem` |
