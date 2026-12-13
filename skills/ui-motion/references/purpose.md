# Purpose, timing and easing

## The four purposes

| Purpose | Question it answers | Examples |
|---|---|---|
| **Feedback** | Did my action register? | Press state, spinner on a button, check on save, field shake on error |
| **Orientation** | Where did this come from, where did it go? | A panel sliding from the edge its button sits on, a dialog growing from its trigger, a deleted row collapsing |
| **Continuity** | Is this the same thing, changed? | A thumbnail becoming the detail image, a tab underline sliding to the new tab, a list reordering |
| **Attention** | What should I look at now? | A new notification arriving, a validation summary appearing; once, never looping |

A row that can't name one of these is decoration. Cut it, even when it looks nice. A row with "attention" that repeats or loops is cut too, unless it shows ongoing work (a spinner, a progress bar).

## The mode's budget

- **Operate** (apps, dashboards, settings): feedback and orientation. Continuity where it prevents the user losing their place. No entrance choreography on load.
- **Read** (docs, articles): almost nothing. Feedback on controls; no scroll effects.
- **Persuade** (landing, marketing): everything Operate gets, plus one signature moment, planned as a single sequence rather than effects spread over every section.

Motion the user triggers (opening, expanding, confirming) is always in budget, as long as it makes the change easier to follow.

## Duration

Use the token closest to these ranges. Larger distance and larger elements take longer; small elements and frequent actions take less.

| Motion | Token | Range |
|---|---|---|
| Press, hover, toggle, focus ring | `fast` | 100–150ms |
| Small state change: a chip, a tooltip, a menu opening | `base` | 150–250ms |
| Panels, drawers, dialogs, route transitions | `slow` | 250–400ms |
| Shared element moving across the screen | `slow` or a dedicated token | 300–500ms |

- Exits are a little faster than entrances (about 75% of the duration): the user has already decided to move on.
- Anything over 500ms needs a reason. Nothing the user waits on to continue should run longer than that.
- Something the user does many times a minute (a keyboard shortcut, a command palette) opens instantly or nearly so.

## Easing

- **Entering** (appears, moves into place): decelerates, an ease-out curve. It arrives fast and settles.
- **Leaving** (disappears, moves away): accelerates, an ease-in curve.
- **Changing in place** (resize, recolor, move on screen): the standard ease-in-out curve.
- **Linear** only for things with no start or end: spinners, progress, scroll-linked effects.
- **Springs** for motion the user drags or flings, so it keeps their velocity. CSS can approximate one with `linear()`; libraries do it properly.

## Choreography

When several things move together:

- Move them as one unit when they belong together; stagger only items in a list, by 20–40ms each, capped at about 6 items (the rest appear with the last).
- Move from where the cause is: a menu opens from its button, a toast enters from the edge it sits on.
- Direction carries meaning. Forward in a hierarchy moves in the reading direction, back reverses it. Siblings (tabs, filters) cross-fade or slide a shared indicator; they don't slide whole pages sideways.
- Only one thing claims attention at a time.

## What to cut

- Every section fading up as it scrolls into view.
- Every card lifting on hover in a grid of cards.
- Loops and idle animations on Operate surfaces.
- Animation on first page load in an app.
- Bounces and overshoot outside of playful, Persuade surfaces.
- Motion that delays what the user asked for: a menu that animates for 400ms before it can be clicked.

## Reduced motion

`prefers-reduced-motion: reduce` means remove movement: slides, scaling, parallax, zooms, and shared-element flights across the screen. It doesn't mean remove every change.

- Replace movement with a short opacity fade, or an instant change.
- Keep fades that carry meaning (a toast appearing, a skeleton becoming content) at about 150ms, opacity only.
- Spinners and progress indicators keep running; they show the app is working. Time them with a fixed duration or their own token, never `fast`, `base` or `slow`: the reduced-motion block makes those near-instant, which would make a spinner whirl.
- Write the reduced-motion behaviour in the plan's last column, then build exactly that. The token-level block in `design-tokens` makes most durations near-instant; meaningful fades use their own token that block leaves alone.
