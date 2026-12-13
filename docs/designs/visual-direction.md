# Design: `visual-direction` skill

Renamed on 2026-12-14: `visual-direction` is now `jbf-ui-direction`. This doc keeps the names used when it was written.

Status: built in `skills/visual-direction/` (2026-12-13).

## Job

When an agent builds or reshapes UI, it picks a deliberate look that suits the subject before writing code. It checks that look against the defaults agents usually produce, builds it, and inspects the rendered result.

The failure it prevents: UI that looks generated. That means the same few looks whatever the subject, template chrome, and type or color that nobody chose.

## Proposed shape

```
skills/visual-direction/
├── SKILL.md                 # steps, always loaded when the skill fires
└── references/
    ├── defaults.md          # the common AI looks, overused fonts, template chrome
    ├── craft-floor.md       # mechanical quality checks before calling it done
    └── copy.md              # writing inside a design (labels, CTAs, errors, empty states)
```

**Invocation:** model-invoked. The agent has to reach it by itself whenever it's about to build UI, so it keeps a description. The cost is one always-loaded line.

**Draft description:** "Sets a deliberate visual direction (palette, type, layout) before building or redesigning UI: pages, screens, components, landing pages, dashboards. Use when starting new UI, restyling, or when a page looks generic or AI-made."

### Steps in `SKILL.md`

1. **Find what's already true.** Read `DESIGN.md` if there is one, plus the current tokens, theme config, fonts and components. Then classify the request:
   - **Extend:** a new part of an existing look. Keep the look and solve only the new content. Skip to step 6.
   - **Refine:** improve the existing look. Keep its identity; change only what's in scope.
   - **New or redesign:** choose a look. A redesign treats the old look as evidence, not a constraint.
2. **Choose the mode.** Persuade (marketing, pricing), Operate (apps, dashboards, tools), Read (docs, articles) or Experience (portfolios, showcases). Persuade and Experience get bold choices. Operate and Read get precision and restraint, and familiar patterns are fine there.
3. **Ground it in the subject.** Pin down the subject, the audience, the surface's main job, and the physical scene of use (who uses it, where, in what light). Read the codebase first. Ask at most two questions, and only if the answers would change the design.
4. **Write the direction.** A short plan before any code:
   - **Thesis:** the one idea this surface owns, and the category default it refuses.
   - **Palette:** a color strategy (restrained, committed, full, or drenched), then 4–6 named hex values. Light or dark follows from the scene of use.
   - **Type:** faces and roles (one or two families), and the scale.
   - **Layout:** a first-viewport concept as one sentence plus an ASCII wireframe, with alignment.
   - **Signature:** the one memorable element. Everything else stays quiet.
5. **Check it against the defaults.** Compare the plan with `references/defaults.md`. If any part would come out the same for any similar brief, revise it and say what changed and why. **The brief wins:** if the user named a look, follow it exactly, even when it's on the list.
6. **Build.** Use real content and the project's own stack and components. Read `references/copy.md` when writing interface text.
7. **Look and fix.** Render it, screenshot it at mobile and desktop sizes if the environment allows, and go through `references/craft-floor.md`. Fix everything one look reveals, then look once more.
8. **Record it.** For a new or redesigned look, write or update `DESIGN.md` with the direction from step 4, so later sessions extend it instead of reinventing it.

**Completion criterion:** the direction is written down, checked against the defaults, built, and has passed every item on the craft floor at both sizes.

### What each reference file holds

- **`defaults.md`:** the clusters of common AI looks (cream and serif with a terracotta accent; near-black with one neon accent; broadsheet hairlines; the SaaS card kit; flat ink with hard offset shadows). Template chrome (eyebrow labels, 01/02/03 numbering on content that isn't a sequence, a big-number hero, gradient text, glass as decoration, a colored bar down one side of a card, `·`-joined meta strings, `→` on every link). Overused display faces. Motion defaults (a fade-up on every section, hover effects on every card).
- **`craft-floor.md`:** contrast (at least 4.5:1 for body text, 3:1 for large text), measure (65–75ch), the type scale and line height, more space above a heading than below it, every state (hover, focus, disabled, loading, error, empty), visible keyboard focus, reduced motion, responsive down to 360px, real icons (no emoji as icons), themed selection and focus rings, CSS specificity collisions.
- **`copy.md`:** name things the way users would, active verbs on buttons, the same action name through a whole flow, errors that say what went wrong and how to fix it, empty states that invite action, sentence case.

## Out of scope

- Token architecture and Tailwind theming
- Full WCAG audits and screen-reader testing
- Animation implementation
- React component structure

## Decisions

1. **Name:** `visual-direction`.
2. **`DESIGN.md`:** yes. Written at the project root for a new look, a redesign, or an established look that had no record.
3. **Screenshots:** required, at 390px and 1440px. If no browser tool is available, the skill stops and asks the user.
4. **Scope:** carries through the build and the look-and-fix loop.
5. **Format:** plain Markdown, with no scripts, hooks or external services.

## Revision 2: weaknesses addressed (Markdown only)

| Weakness | Fix |
|---|---|
| Nothing enforces it | A fresh-eyes review (`references/review.md`), run by a subagent with no conversation history when possible. It returns a fixed-format verdict and craft-floor table. The final reply must include captures and the verdict. At most two fix rounds. |
| Only one direction | Persuade and Experience surfaces get three directions that differ in kind (step 4) |
| No approval pause | Step 6 waits for the user to pick, unless they said to proceed or the run is unattended |
| No imagery guidance | `references/imagery.md`: source order, licensed stock checked to load, no decorative stand-ins |
| No focused fixes | `references/adjustments.md`: eight named moves, mapped from the user's own words, used on the Refine branch |
| Defaults list goes stale | Step 4 writes a reflex plan, the model's own current default, and step 5 compares against it as well as the list. The list carries a review date. |
