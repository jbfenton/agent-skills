---
name: jbf-ui-motion
description: Plans and builds UI motion where every animation has a stated purpose (feedback, orientation, continuity or attention), uses the motion tokens, respects reduced motion and stays interruptible, then checks it with frame captures and a performance trace. Use when adding or changing animations, transitions, hover and press feedback, page or route transitions, React view transitions, shared-element or list animations, or scroll effects, or when motion feels janky or excessive.
---

# UI motion

Every motion answers one **purpose**: *feedback* (the action registered), *orientation* (where this came from or went), *continuity* (this is the same thing, changed), or *attention* (look here, once). Motion without a purpose is cut. Plan the motion first, build it on the tokens, then look at it moving.

**The project wins.** Use its motion tokens, its animation library if it has one, and its reduced-motion handling. New durations and easings are added through the `jbf-ui-tokens` skill.

## 1. Find what's already true

Look before animating:

- the motion tokens: durations and easings in the Tokens section of `DESIGN.md` or the token file, and the reduced-motion block
- the animation library in use, if any: Motion (`motion` or `framer-motion`), GSAP, `react-spring`, or CSS only
- the React and Next.js versions (`package.json`); `<ViewTransition>` needs React 19.3+. In Next.js, follow the installed version's View Transitions guide (under `node_modules/next/dist/docs/` when present): older versions needed an experimental flag and `unstable_ViewTransition`
- the surface's mode from `DESIGN.md`: **Operate** surfaces get feedback and orientation only; **Persuade** surfaces may add one signature moment

This step is done when the tokens, library and versions are listed.

## 2. Write the motion plan

One row per motion:

| Trigger | What moves | Purpose | Duration / easing | Tool | Reduced motion |
|---|---|---|---|---|---|
| Open filter panel | Panel slides in from the start edge | Orientation | `slow` / enter | CSS | Fades in, no slide |
| Save pressed | Button shows a spinner, then a check | Feedback | `fast` / standard | CSS | Same, no scale |

Read `references/purpose.md` for timing, easing and what to cut. Cut every row without a purpose. This step is done when every remaining row has all six cells.

## 3. Choose the tool

For each row, the first that fits:

1. **CSS** for state changes, entrances and exits (`transition`, `@starting-style`, keyframes). Read `references/css.md`.
2. **View transitions** for route changes, shared elements moving between screens, and list reorders. Read `references/view-transitions.md` before writing any of these.
3. **The project's library** for springs, gestures, drag and layout animation. Read `references/libraries.md`. With no library, ask before adding one.

For loading, success, error, toast and list feedback, also read `references/feedback.md`.

## 4. Build

- Animate `transform` and `opacity` (and `filter`, `clip-path` where smooth). Layout properties never animate per frame.
- Durations and easings come from the tokens.
- Every motion can be interrupted: triggering it again mid-way reverses or retargets from where it is.
- Content is visible without the animation. Nothing waits at `opacity: 0` for JavaScript.
- Reduced motion removes movement and keeps short fades that carry meaning, as the plan's last column says.
- Focus lands where the plan's change puts the user: into an opened panel, back on the trigger when it closes.

## 5. Check

Follow `references/checks.md`:

- capture start, middle and end frames of each planned motion into `.design-review/motion/`
- run a performance trace on the heaviest motion
- repeat with reduced motion emulated
- trigger each motion again mid-way, and walk focus and back navigation

If no browser tool is available, stop and tell the user the motion can't be checked yet. Ask whether to enable a browser tool or finish unverified. Tell the user to add `.design-review/` to `.gitignore`.

Fix what fails and check again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the tokens, library and versions found in step 1
- the motion plan, and the rows cut for having no purpose
- the frame capture paths for every row, and the reduced-motion captures
- the trace result: dropped frames or long animation frames, if any
- the interruption, focus and back-navigation results

A run without frame captures and the reduced-motion pass isn't finished.
