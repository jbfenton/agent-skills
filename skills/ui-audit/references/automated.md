# Automated scan

A scanner reliably catches missing names, missing labels, invalid ARIA, many contrast failures and missing document structure. It can't judge focus order, whether a name makes sense, keyboard operation of custom widgets, or announcements. Treat its output as one input to the audit.

## Choosing how to run axe

Use the first that applies:

1. **The project already runs axe** (`@axe-core/playwright`, `cypress-axe`, `jest-axe`, Storybook's a11y addon): run that, pointed at the pages and states in scope. Add a temporary test or story if the scope isn't covered, and remove it afterwards unless the user wants to keep it.
2. **Playwright is installed:** write a temporary script at the project root (so it finds the project's packages; a script elsewhere can't import them), have it open each page, set up each state and inject axe from `node_modules`. Delete the script when the audit is done:

   ```js
   // audit-axe.mjs at the project root; run with: node audit-axe.mjs
   import { chromium } from 'playwright';   // or '@playwright/test', whichever package.json has
   import { createRequire } from 'node:module';
   const require = createRequire(import.meta.url);
   const axePath = require.resolve('axe-core/axe.min.js');

   const browser = await chromium.launch();
   const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
   await page.goto('http://localhost:3000/checkout');
   // set up the state here: open the menu, submit the empty form...
   await page.addScriptTag({ path: axePath });
   const results = await page.evaluate(() => axe.run(document, {
     runOnly: { type: 'tag', values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice'] },
   }));
   console.log(JSON.stringify(results.violations, null, 2));
   await browser.close();
   ```

   `axe-core` is often already in `node_modules` as a dependency of `eslint-plugin-jsx-a11y`; check with `ls node_modules/axe-core`.
3. **Only a browser tool:** ask the user which they prefer: install `axe-core` as a dev dependency and use option 2, or load it into the page from a CDN for this audit (`https://cdn.jsdelivr.net/npm/axe-core@4/axe.min.js`), which sends a request from their browser to a third party. Then run the same `axe.run` call through the browser tool's script runner. A page with a Content Security Policy may refuse the CDN script; if `typeof axe` is still `'undefined'` after loading it, use option 2.
4. **None allowed:** skip the scan, say so in the report, and rely on the walks.

Run the scan at 390px and 1440px, and in each theme. Run it again in every state from step 2: axe only sees what is in the DOM, so a closed menu is never checked.

## Reading the results

Each violation has an `id` (the rule), an `impact`, `tags` (the WCAG criteria), and `nodes` with a CSS selector and an HTML snippet per failing element.

- **Group by cause.** Fifty `color-contrast` nodes are usually two token roles. Find the shared cause and report one finding with the list of locations.
- **Map to source.** Search the code for the snippet's text, classes or component name to get `file:line`.
- **Check each one.** `color-contrast` reports text over images and gradients as "incomplete" rather than a violation; measure those by hand (`manual.md`). Read `incomplete` results too: they are checks axe couldn't decide.
- **Translate impact into severity** with `report.md`. Axe's `impact` describes the rule, not this page; a "serious" rule on a decorative footer link may be minor here, and a "moderate" rule on the checkout button may be a blocker.

## Linting

If `eslint-plugin-jsx-a11y` (or the Vue or Svelte equivalent) is configured, run the project's lint over the files in scope and include its accessibility warnings. If it isn't configured, mention it in the report as a recommendation; don't add it unasked.
