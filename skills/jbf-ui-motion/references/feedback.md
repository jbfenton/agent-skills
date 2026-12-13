# Feedback motion

Feedback tells the user their action registered and what happened. The states themselves (what "loading" or "invalid" means for a component) belong to the component's contract in the `jbf-ui-components` skill; this file is how they move.

## Press and hover

- Press: a small scale (0.96–0.98) or a darker fill, `fast`, on `:active`. It must show within 100ms of the press.
- Hover: a fill or color change, `fast`, inside `@media (hover: hover)`. Hover never moves layout or reveals something only hover can reach.
- Focus: the focus ring appears instantly. Never transition it in.

## Buttons that start work

1. On press, the button enters its pending state at once: disabled for repeat presses, label kept (or kept in the accessible name), a spinner in place of the icon or beside the label. Keep the button's width fixed so the row doesn't shift.
2. Show the spinner only if the work takes longer than about 300ms; faster results skip it, so it doesn't flash.
3. On success, show a check or a short "Saved" for about 1.5 seconds, then return to rest. If the result is visible elsewhere (the list updated), skip the check.
4. On failure, return to rest and show the error where the user is looking (next to the button or the field), with a short shake only if it adds clarity.

Announce outcomes that aren't otherwise visible through a polite live region.

## Fields

- Validation errors appear when the field loses focus or on submit, not on every keystroke. The message fades in (`base`, opacity only) and reserves its space, or the space below is already there, so the form doesn't jump.
- One shake (`base`, a few pixels) is acceptable on submit of an invalid field; never on every keystroke.
- On submit with errors, move focus to the first invalid field or an error summary.

## Toasts and notifications

- Enter from the edge they sit on, `base` or `slow` with ease-out; leave faster with ease-in. New toasts push existing ones rather than overlapping.
- A toast that auto-dismisses stays at least 5 seconds, pauses while hovered or focused, and is never the only place an error is reported.
- Under reduced motion: fade only.

## Optimistic changes

When the UI updates before the server confirms (see the `jbf-ui-data` skill for when to do this):

- Show the change at once with no special motion, or a subtle pending style (reduced opacity) if failure is common.
- On failure, revert with a visible motion (the item returning to its place) and a message saying what didn't save. A silent revert reads as a bug.

## Lists: add, remove, reorder

- Added item: fades and expands into place (`base`); the items below glide down rather than jump.
- Removed item: fades, then collapses its height, so the items below close the gap smoothly. Offer undo for destructive removals instead of confirming up front.
- Reorder: items move to their new positions (continuity). In React, use a view transition with a stable `key` on each item, or the project's library's layout animation.
- Large lists (more than about 50 visible items) skip per-item motion.

## Loading content

- Under about 300ms: show nothing; the content just appears.
- Longer: a skeleton shaped like the content, with no shimmer on Operate surfaces, or a slow one at low contrast. When content arrives, it replaces the skeleton with a short fade, and the layout doesn't move.
- Long operations: a progress bar with real progress when you have it; otherwise an indeterminate indicator and a sentence about what's happening.

## Copy, toggle, select

- Copy to clipboard: the icon swaps to a check for about 1.5 seconds, plus a live-region announcement.
- Switches: the thumb slides (`fast`), and the track color changes with it.
- Selection in a group (tabs, segmented controls): an indicator slides to the new item (continuity). Contents of sibling tabs swap with a cross-fade or instantly, never a sideways slide.
