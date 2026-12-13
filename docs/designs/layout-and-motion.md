# Design: layout and motion skills

Renamed on 2026-12-14: `responsive-layout` is now `jbf-ui-layout`, `ui-motion` is now `jbf-ui-motion`. This doc keeps the names used when it was written.

Status: built in `skills/responsive-layout/` and `skills/ui-motion/`, with a Tweak request type added to `visual-direction` (2026-12-13). React `<ViewTransition>` and Next.js support checked against the official React and Next.js docs that day.

This covers how a UI adapts to the space it gets and how it moves. It proposes **two skills**, `responsive-layout` and `ui-motion`, plus a small addition to `visual-direction` for targeted edits.

## The jobs

### `responsive-layout`: a layout that holds at every width

When an agent builds or fixes a layout, it decides how each region reflows as space shrinks, builds that with the fewest breakpoints it can, and proves it with a width sweep.

It prevents these failures:

- **Device breakpoints:** layouts that switch at "tablet" and "desktop" widths and break in between.
- **Viewport-bound components:** a card that only lays out right in one column width, because it reads the screen size instead of its own container.
- **Overflow:** horizontal scroll from fixed widths, long words, tables and code blocks.
- **Mobile viewport bugs:** `100vh` hidden behind the browser's toolbars, content under the notch, inputs that zoom the page.
- **Small targets:** controls too small or too close together to tap.
- **Two-width testing:** a layout checked at 390px and 1440px and broken at 800px.

### `ui-motion`: motion with a purpose

When an agent adds or changes animation, each motion has a stated purpose (feedback, orientation, continuity or attention), uses the motion tokens, works with reduced motion and never holds content hostage. Then the agent proves it by looking at the motion, not just the code.

It prevents these failures:

- **Decorative motion:** everything fades up on scroll, every card lifts on hover, no single planned moment.
- **Janky motion:** animating `width`, `height`, `top` or `box-shadow`, or reading layout every frame.
- **Hidden content:** content that starts at `opacity: 0` and stays invisible when JavaScript is late or the animation never runs.
- **Ignored preferences:** no reduced-motion handling, or a blanket override that also kills meaningful fades.
- **Uninterruptible motion:** animations that queue up or jump when triggered again mid-way.
- **Wrong tool:** a heavy animation library added for a hover state, or hand-rolled route transitions where the framework offers view transitions.
- **Broken view transitions:** page-level transitions that never fire, fire on every navigation, or slide sideways between sibling tabs.

### Targeted edits, in `visual-direction`

When the user points at one element ("make this button less tall", a screenshot with a circle), the agent finds that exact element in the source, changes only what was asked, and shows a before and after capture of that element. This becomes a fourth request type in `visual-direction` step 1.

## Where they sit

| Skill | Owns |
|---|---|
| `visual-direction` | The look: layout composition, the mode's motion budget, the craft floor |
| `design-tokens` | Breakpoint, width, duration and easing tokens, and reduced motion at the token level |
| `ui-components` | A component's states and behaviour (what "loading" or "open" means) |
| **`responsive-layout`** | How regions and components reflow, and the width sweep that proves it |
| **`ui-motion`** | How things move between states and screens, including view transitions |

`ui-motion` animates states that `ui-components` defines. `responsive-layout` builds the layout `visual-direction` composes. Both read their values from `design-tokens` and add tokens through it.

## Proposed shape

```
skills/responsive-layout/
├── SKILL.md
└── references/
    ├── patterns.md          # intrinsic layouts first: auto-fit grids, sidebar, switcher, cluster, stack; nav, tables, forms, media
    ├── container-queries.md # when a component should read its container, containment, units, Tailwind @container, fallbacks
    ├── fluid.md             # clamp(), min() and max(), dynamic viewport units, safe areas, logical properties
    └── checks.md            # the width sweep, zoom and text size, touch targets, long and translated content, the failure catalogue

skills/ui-motion/
├── SKILL.md
└── references/
    ├── purpose.md           # the four purposes, timing and easing by distance and size, the mode's budget, what to cut
    ├── css.md               # transitions, @starting-style, keyframes, interruptibility, scroll-driven animations as enhancement
    ├── feedback.md          # press, loading and success on buttons, field errors, toasts, optimistic changes, list add and remove
    ├── view-transitions.md  # React <ViewTransition> and Next.js; the browser View Transition API without React
    ├── libraries.md         # working inside Motion or GSAP when the project has them, and when adding one is worth asking
    └── checks.md            # frame captures, performance trace, reduced motion, interruption, focus and back navigation
```

### `responsive-layout` steps

1. **Find what's already true.** Read the breakpoint and width tokens, the Tailwind or CSS config, the layout primitives the project already has, and whether container queries are in use. The project's breakpoints win; add one only where content breaks.
2. **Map the regions.** For each region of the screen, record its priority and what it does as space shrinks: stack, wrap, collapse behind a disclosure, scroll on its own axis, or hide. Write it as a table. This step is done when every region has a rule.
3. **Choose the mechanism**, in order:
   1. intrinsic layout that needs no breakpoint (grid `auto-fit`, flex wrap, `clamp()`);
   2. a container query, for a component that lives in containers of different widths;
   3. a media query, for the page shell.
4. **Build** mobile-first, with logical properties and dynamic viewport units. Follow `patterns.md` and `fluid.md`.
5. **Check** with `checks.md`: sweep from 320px to 1920px, capture 390px and 1440px plus each width where the layout changes into `.design-review/layout/`, check 200% zoom, landscape phone, touch targets, and long content.

**Done** when the sweep shows no overflow and no broken region at any width, and the reply lists the captures and the widths where the layout changes.

### `ui-motion` steps

1. **Find what's already true.** Read the motion tokens, the animation library in use (if any), the React and Next.js versions, and how the project handles reduced motion today. Note the surface's mode from `DESIGN.md`: Operate surfaces get feedback and orientation only, Persuade surfaces may add one signature moment.
2. **Write the motion plan.** A table with one row per motion: trigger, what moves, purpose, duration and easing tokens, and what happens under reduced motion. Cut every row without a purpose. This step is done when every row has all six cells.
3. **Choose the tool** for each row: CSS for state changes and entrances; view transitions for route changes, shared elements and list reorder; the project's library for springs, gestures and layout animation. Read `view-transitions.md` before any route or shared-element motion.
4. **Build.** Transform and opacity, token durations, interruptible, content visible without the animation. Follow `css.md` and `feedback.md`.
5. **Check** with `checks.md`: capture start, middle and end frames into `.design-review/motion/`, run a performance trace on the heaviest motion, repeat with reduced motion emulated, re-trigger each motion mid-way, and confirm focus lands where it should.

**Done** when every row of the plan has frame captures, a reduced-motion capture, and a trace showing no dropped frames, and the reply includes the plan table.

## Out of scope

- Composition and the overall look (`visual-direction`).
- Native mobile, canvas and WebGL animation, and 3D.
- Data loading and optimistic state themselves (`app-data`). `ui-motion` only animates them.
- Print styles.

## Decisions

All taken as recommended on 2026-12-13.

1. **How to split.** Two skills, `responsive-layout` and `ui-motion` (recommended). They are reached at different moments ("it breaks on mobile" vs "add a page transition") and prove themselves differently (a width sweep vs frame captures). The alternatives are one combined skill, which would carry both catalogues on every run, or three skills with view transitions on their own.
2. **Names.** `responsive-layout` and `ui-motion` (recommended). `ui-motion` matches `ui-components` and avoids `motion`, the name of a popular animation library. Alternatives: `layout`, `animation`, `motion-design`.
3. **Targeted edits.** Add a "Tweak" request type to `visual-direction` step 1 (recommended): find the element, change only what was asked, capture that element before and after. The alternatives are a separate skill, or leaving it out.
4. **View transitions coverage.** Cover React `<ViewTransition>` for React 19.3+ and the Next.js App Router, plus the browser View Transition API (`document.startViewTransition` and cross-document `@view-transition`) for everything else (recommended). The alternative is React only.
5. **Animation libraries.** CSS first. Use Motion or GSAP when the project already has them, and ask before adding one, which is worth it only for springs, gestures or layout animation (recommended). The alternative is to make Motion the default for React projects.
6. **Scroll-driven effects.** Include CSS scroll-driven animations and reveal-on-scroll as progressive enhancement, behind the purpose rule, with a note that `visual-direction` treats blanket scroll reveals as a cliché (recommended). The alternative is to leave scroll effects out.
7. **How motion is checked.** Pause the page's animations with the Web Animations API and capture start, middle and end frames, plus a performance trace and a recording when the browser tool supports one (recommended). The alternative is a performance trace only.
8. **Touch targets.** 24px minimum with spacing, the WCAG 2.2 AA floor, and 44px for primary touch controls (recommended). The alternative is 44px everywhere, which is hard to meet in dense Operate screens.
9. **Reduced motion.** Remove movement (slides, scaling, parallax) and keep short opacity fades that carry meaning, building on the duration tokens in `design-tokens` (recommended). The alternative is to set every duration to zero.
