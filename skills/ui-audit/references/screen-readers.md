# Screen-reader script

An agent can read the accessibility tree but can't hear what a screen reader says, or how it says it. Write a short script the user can run in about fifteen minutes, covering the flows in scope. Save it as `.design-review/audit/screen-reader-script.md`.

If the project already automates a screen reader (for example with Guidepup), run the script through it and record what was spoken instead.

## Which screen readers

Pick from the user's audience; with no information, the first two:

| Screen reader | Platform and browser | Start and stop |
|---|---|---|
| VoiceOver | macOS, Safari | Cmd+F5 |
| NVDA (free) | Windows, Firefox or Chrome | Ctrl+Alt+N; stop with Insert+Q |
| VoiceOver | iOS, Safari | Settings › Accessibility, or triple-click the side button once set up |
| TalkBack | Android, Chrome | Hold both volume keys for 3 seconds once set up |
| JAWS | Windows, Chrome | Commercial; same checks as NVDA |

## Commands the script uses

| Action | VoiceOver (macOS) | NVDA | VoiceOver (iOS) and TalkBack |
|---|---|---|---|
| Next item | VO+Right (VO is Ctrl+Option) | Down arrow | Swipe right |
| Next heading | VO+Cmd+H | H | Rotor to headings, swipe down |
| Next landmark | Rotor (VO+U) | D | Rotor to landmarks |
| List of links and headings | VO+U | Insert+F7 | Rotor |
| Next form field | VO+Cmd+J | F | Rotor to form controls |
| Activate | VO+Space | Enter or Space | Double-tap |
| Read from here | VO+A | Insert+Down arrow | Two-finger swipe down |

NVDA switches between browse mode (reading) and focus mode (typing into controls) on its own; Insert+Space switches by hand.

## The script

For each flow, write steps in this shape, filled in with the page's real names:

```markdown
## Checkout: shipping step (VoiceOver, macOS Safari)

1. Open http://localhost:3000/checkout and start VoiceOver.
2. Open the headings list (VO+U, then arrows to Headings).
   Expect: "Checkout" (level 1), "Shipping address" (level 2), "Delivery method" (level 2).
3. Jump to the first form field (VO+Cmd+J).
   Expect: "Full name, edit text, required".
4. Leave every field empty and activate "Continue to payment".
   Expect: focus on "Full name", with "Enter your full name" read as its error.
5. Fill the form and continue.
   Expect: "Payment" announced as the new step, or focus on its heading.

Record anything that differs from "Expect", word for word.
```

Every script covers, for each flow:

- the page's headings and landmarks
- each custom widget: its role, name and state as it changes (opening a menu, selecting a tab)
- each form: labels, required state, errors and where focus goes
- each dynamic update: toasts, result counts, loading and saved messages
- each route change: what is announced, and where focus lands

## Using the results

When the user reports differences, add each as a finding with the screen reader and browser named, then fix it through the owning skill like any other finding.
