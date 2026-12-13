# Imagery

Pictures are evidence for what the words claim. Show the real thing being used.

## Sources, in order

1. **The user's own assets:** product photos, screenshots, logos, team and location photos. Look in the repo (`public/`, `assets/`, `static/`) before looking anywhere else.
2. **The product itself, built live:** for software, its real UI rendered as HTML with realistic data, showing what the product works on. Use this rather than a generic dashboard mockup.
3. **Licensed stock:** search for the concrete thing or place, not the industry it belongs to. For a bike shop, search "steel touring bike leaning on a brick wall", not "cycling". Use sources with a clear licence (Unsplash, Pexels, Wikimedia Commons), open every URL to confirm it loads, and credit it where the licence asks.
4. **Authored illustration or diagrams:** only when the direction calls for them, drawn in one consistent technique.

When none of these fit, leave a clearly labelled slot sized for the real asset, and list it in the final reply. Don't fill it with something worse.

## Choose and place

- A single strong picture does more than a handful of adequate ones.
- Art-direct the crop, and keep the aspect ratios consistent within a section. Set explicit width and height (or `aspect-ratio`) so nothing shifts while loading.
- Images carry the subject's real materials and colors. Pull palette accents from them when that strengthens the direction.
- Text over an image needs a scrim, a solid panel or a calm region of the image to stay legible. Check its contrast like any other text.

## Filler to avoid

Gradient blobs, frosted panels, abstract 3D shapes, stock icon tiles and polygon `clip-path` cutouts sitting in a spot meant for a real picture. They dress up the gap instead of filling it. Made-up logos, testimonials and customer photos count as invented facts: list them for the user to replace.

## Accessibility and weight

- Informative images get alt text that says what they show. Decorative images get `alt=""`.
- Serve modern formats (AVIF or WebP) at the sizes they render at, and lazy-load anything below the first viewport.
