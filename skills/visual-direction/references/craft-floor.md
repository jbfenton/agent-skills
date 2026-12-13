# Craft floor

These are the mechanical checks every surface passes before it's done, whatever its direction. Check them all against each capture. Measure what the browser actually renders, not what you believe the CSS says.

## Legibility

- **Contrast:** at least 4.5:1 for body text and placeholders, and at least 3:1 for large text and UI boundaries. On a colored background, take secondary text from that background's hue rather than from a neutral grey.
- **Measure:** body text runs 65–75 characters per line. Serif body copy needs a little more leading than sans.
- **Line height:** headings 1.1–1.3, body 1.5–1.7, UI labels 1.2–1.4.
- **Scale:** clear steps in size and weight; display type no larger than 6rem; letter-spacing no tighter than -0.04em; headings wrapped so no single word is left alone on the last line.
- **Overflow:** real copy at every width, with long names, long numbers and translated strings fitting without clipping.

## Space and depth

- Elements that belong together sit close; separate groups get room to breathe. Each heading sits nearer to the content it introduces than to whatever comes before it.
- One spacing rhythm through the whole surface.
- Shadows imply a light source, so they have an offset and a soft blur. A colored glow with no offset is ornament.

## States and input

- Every interactive state is designed rather than left to browser defaults: hover, focus, pressed, disabled, loading, error, empty.
- Keyboard focus is visible on every interactive element.
- Touch targets are at least 24×24px with spacing, and primary touch controls 44×44px.
- Controls work: no dead links or buttons in the delivered surface.

## Responsiveness and motion

For building and proving these, use the `responsive-layout` and `ui-motion` skills.

- The layout holds from 320px to 1440px+, with no horizontal scroll and no zoom lock.
- `prefers-reduced-motion` is respected, and content is visible without waiting for any animation.
- Animations use transform and opacity (and filter, clip-path or mask where smooth). Easing decelerates into place, never linear.

## Finish

- All icons come from one family (a published library or a custom set), matched in line thickness and size.
- Fonts are actually loaded rather than falling back to whatever is installed.
- Details the browser would otherwise style get styled to match: selection color, caret, focus ring, link underline offset. Numbers in tables line up using tabular figures.
- CSS specificity doesn't fight itself: no type selector undoing a class's spacing between sections.
- Nothing the brief asked for is missing, and each item is easy to spot.
