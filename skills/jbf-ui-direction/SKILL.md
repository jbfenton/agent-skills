---
name: jbf-ui-direction
description: Sets a deliberate visual direction (palette, type, layout) before building or restyling UI, then builds it and checks the render. Use for new pages, screens, components, landing pages or dashboards, for redesigns, and when UI looks generic or AI-made.
---

# Visual direction

Give every surface a look chosen for its subject, not the look any similar brief would get. Act like a designer hired because the last agency kept delivering look-alike templates: make specific choices, concentrate the boldness in a single spot, and prove the result by looking at it.

**The brief wins.** When the user names a look, font, palette or era, follow it exactly, even when `references/defaults.md` lists it.

## 1. Find what's already true

Read `DESIGN.md` at the project root if there is one. If it doesn't follow the template in step 9, another tool probably wrote it: use it as context about the existing look, and keep its format when you update it. Then read the tokens, theme config, global CSS, fonts and the components near the target, and classify the request:

- **Extend:** a new section, component or state inside an existing look. Inherit the look and resolve only content, hierarchy and states. Go to step 7.
- **Refine:** improve an existing look. Keep its identity, its copy, and everything outside the scope of the request. Read `references/adjustments.md`, name the adjustment the request calls for, and go to step 7.
- **Tweak:** the user points at one element (a selection, a screenshot with a mark, "this button") and asks for a visual change. Find the exact element and the file and line that own it, and match the scope the user gave: one card means one card, unless they say all of them. Change only the styles or markup that produce the asked-for result, keeping the element's behavior, accessibility attributes, responsive rules and token usage. Capture that element before and after at 390px and 1440px into `.design-review/tweak/`, and confirm nothing else on the page moved (with no browser tool, stop and ask as step 8 says), and tell the user to add `.design-review/` to `.gitignore`. Then stop; steps 2–9 don't apply. When several tweaks arrive together, handle each one on its own; if two target the same element, the later one wins.
- **New or redesign:** choose a look. On a redesign, keep the product's facts, content and function, and use the old look to learn about the subject, not as something to preserve.

No `DESIGN.md` doesn't mean a blank slate. If the code already shows a consistent look, treat it as established: extend or refine it, and record it in step 9.

## 2. Choose the mode

The surface sets the mode, not the product, and the mode sets the ambition:

| Mode | Surfaces | Ambition |
|---|---|---|
| **Persuade** | Landing, marketing, pricing pages | Bold: a point of view, committed color, a signature moment |
| **Operate** | Apps, dashboards, tools, settings | Exactness over flair: easy to scan, consistent, and conventional where conventions help |
| **Read** | Docs, articles, help | Built for comprehension: measure, hierarchy, wayfinding |
| **Experience** | Portfolios, galleries, showcases | The work is the star; the interface steps back |

## 3. Ground it in the subject

Establish four facts:

- **Subject:** what this is, in the vocabulary, materials and objects of its own world. A category such as "SaaS" or "bakery" isn't a subject.
- **Audience:** who uses it.
- **Job:** the one thing this surface must get done.
- **Scene of use:** the people, the setting, and the lighting it's used in.

Take them from the brief and the codebase first (README, routes, existing copy). Ask at most two questions, and only when the answer would change the design. Offer a concrete proposed answer with each question.

## 4. Write the directions

First, write your **reflex plan**: a three-line palette, type and layout you'd produce for this category with no brief at all. That's the default this surface has to beat. Keep it for step 5.

Then write the direction. For Persuade and Experience surfaces, write **three** directions. They must differ in kind: a different palette strategy, different type, and a different first-viewport structure, not three variations on one idea. Other modes get one direction.

Each direction has:

- **Thesis:** the single claim this surface stakes out, and the obvious choice for its category that it turns down.
- **Palette:** pick a strategy first. *Restrained*: neutrals tinted toward the subject, plus one accent. *Committed*: a single strong hue claims roughly a third to over half of the area. *Full*: three or four colors, each with a named role. *Drenched*: color fills the whole surface. Then give 4–6 named hex values with their roles. Let the scene of use decide light or dark.
- **Type:** one or two families with their roles (if two, they must be clearly distinct), a type scale, and the body measure.
- **Layout:** the first viewport as one sentence plus an ASCII wireframe, with its alignment.
- **Signature:** the element people will remember. Everything else supports it without competing.
- **Imagery:** what pictures the surface needs and where they come from (`references/imagery.md`).

Adjectives like "clean, modern, trustworthy" describe a feeling, not a decision. Replace them with specifics.

## 5. Check against the defaults

Read `references/defaults.md`. Compare every direction against it and against your reflex plan from step 4. A block fails when:

- it matches or sits near the reflex plan,
- it matches an entry in `defaults.md`, or
- it's predictable from the kind of product alone.

Revise every block that fails, and say what changed and why. This step is done when each block is either specific to this brief or pinned by it.

## 6. Get approval

For a new look or a redesign, present the direction or directions, recommend one, and **wait for the user to pick** before building. Show each direction as its thesis, palette swatches (hex values with names), type pairing, and ASCII wireframe.

If the user said to go ahead without check-ins, or you're running unattended, build the recommended direction and say that you chose it.

## 7. Build

Build in the project's own stack, with its components, tokens and conventions. If the project has no token system, set one up with the `jbf-ui-tokens` skill first, so the look lands as tokens rather than hardcoded values. Commit fully to the chosen direction: every control, from navigation to form fields, is built in its language.

Use real content throughout: the product's own names, numbers and copy. Where the brief leaves gaps, write the content at production quality and list every invented fact so the user can replace it. Read `references/copy.md` before writing interface text, and `references/imagery.md` before placing any picture.

## 8. Look and fix

Screenshots are required. Render the surface and capture it at **390px** and **1440px** wide, plus the user's viewport if you know it. Use whatever browser tool the environment offers (a browser extension, Playwright, the project's dev server). Drive hover, focus, open, error and empty states and capture them too. Save the captures under `.design-review/` in the project, and tell the user so they can add that folder to `.gitignore`.

Screenshots can't show exact numbers, so measure them in the browser while you capture: the computed contrast ratio of each text style against its background, font sizes, body line length in characters, and touch-target sizes. Write them to `.design-review/measurements.md`, one line per element and width.

If no browser tool is available, stop and tell the user the result can't be checked yet. Ask whether to enable a browser tool or finish unverified.

**Review with fresh eyes.** If you can start a subagent, give a new one, with no history from this conversation, the instructions in `references/review.md` plus:

- the capture paths and `.design-review/measurements.md`
- the page URL, if the reviewer can open a browser
- the chosen direction
- the paths to `references/craft-floor.md` and `references/defaults.md`

If you can't start a subagent, follow `references/review.md` yourself, opening every capture.

Fix every finding the review reports in a single batch, capture again, and send the new captures back for review. Stop when the review returns **ship**, or after two fix rounds. If you stop on the round limit, list the findings still open.

## 9. Record it

Create or update the project-root `DESIGN.md` for a new look, a redesign, or an established look that had no `DESIGN.md`. For extend and refine requests, update it only when the user approved a lasting change to the system.

```markdown
# Design

## Direction
- Mode: <Persuade | Operate | Read | Experience>
- Subject: <subject, audience, job, scene of use>
- Thesis: <the claim this surface stakes out; the category choice it turns down>
- Signature: <the element people will remember>

## Palette
Strategy: <restrained | committed | full | drenched>
- `<name>` `#rrggbb`: <role>

## Type
- `<family>`: <role>
- Scale: <steps>; body measure <n>ch

## Layout
<first-viewport concept, alignment, spacing rhythm>

## Imagery
<sources, treatment, aspect ratios>

## Rules
- <lasting decisions specific to this look>

## Tokens
<optional: written and maintained by the jbf-ui-tokens skill; leave it as it is>
```

## Done

The final reply is the evidence. It contains:

- the chosen direction, and what step 5 changed
- the capture paths
- the review's verdict, with its craft-floor table
- the invented facts the user should replace
- whether `DESIGN.md` was written or updated
- for a Tweak, only the element changed, its file, and the before and after captures

A run without captures and a verdict isn't finished; a Tweak needs only its captures.
