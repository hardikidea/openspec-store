---
name: logo-design
description: >-
  Use when the user requests logo design or provides relevant inputs for
  designing professional, scalable logos with complete brand identity
  deliverables including color palettes, typography, format variations, and
  usage guidelines.
license: MIT
metadata:
  category: design
  triggers: [logo, brand, branding, identity, svg, icon, wordmark, favicon, typography, color palette]
  source: awesome-ai-agent-skills
  author: AI Agent Skills Community
  version: 1.0.0
---

# Logo Design

Guide the complete logo design process — from creative brief through final
deliverables. Produce design specifications covering symbol concepts, color
palettes, typography selections, and file format requirements. Apply core
design principles (simplicity, scalability, memorability, versatility) to
ensure logos work across digital screens, print media, favicons, and social
avatars.

## When to Use

- The user requests a logo design or brand identity.
- A structured design brief, concept directions, and final specifications are
  needed.
- File format deliverables (SVG, PNG, ICO) and usage guidelines must be
  specified.

## Workflow

1. **Gather Brand Context** — Collect the brand name, industry, target
   audience, competitors, and personality attributes (e.g., "modern and
   approachable" vs. "luxurious and exclusive"). Ask about existing brand
   colors, fonts, or visual assets that must be incorporated. Determine where
   the logo will primarily appear — website, mobile app, packaging, signage —
   since this shapes format and scalability requirements.

2. **Define the Design Brief** — Synthesize the gathered information into a
   structured design brief that includes brand values, visual direction
   keywords, color preferences, and mandatory constraints. Specify the logo
   types needed: icon/symbol mark, wordmark (logotype), combination mark, and
   favicon/app icon. List required file formats and sizes upfront so
   deliverables are clear.

3. **Generate Concept Directions** — Produce 2-3 distinct concept directions,
   each with a rationale explaining how it reflects the brand. For each
   direction, describe the symbol or letterform treatment, the color palette
   (primary, secondary, accent with hex codes), and the recommended typeface
   pairing. Explain the visual metaphor or design logic behind each concept.

4. **Refine the Selected Concept** — Once the user selects a direction, iterate
   on it. Adjust proportions, letter-spacing, icon weight, and color balance.
   Test the design at multiple sizes — a 16x16 favicon, a 48x48 app icon, a
   200px web header, and a large-format print version — to confirm legibility
   and visual impact at every scale.

5. **Produce Final Deliverables** — Output the complete file specification:
   SVG (vector master), PNG at 512x512, 256x256, 128x128, and 64x64, plus a
   16x16 and 32x32 ICO favicon. Provide light-background and dark-background
   versions, a monochrome version, and a minimum-size guideline. Include a
   one-page brand mark usage guide covering clear space, minimum size, and
   color placement rules.

6. **Document Brand Guidelines** — Deliver a concise style reference listing
   the exact hex/RGB/HSL color values, the typeface names and weights, the
   logo safe zone (clear space equal to the height of a key letter), and
   explicit misuse examples (stretching, recoloring outside the palette,
   placing on busy backgrounds).

## Usage

Provide the agent with your brand name, a description of your business or
product, your target audience, and any visual preferences. The agent will walk
through the workflow above and produce a design brief, concept options, and a
final specification document with all deliverables listed.

## Best Practices

- Design for the smallest size first: if the logo is not legible as a 16x16
  favicon, it is too complex. Simplify the icon until it reads clearly at tiny
  sizes, then scale up.
- Limit the color palette to 2-3 colors: fewer colors improve recognition,
  reduce printing costs, and make the monochrome version more coherent.
- Choose typefaces that match the icon weight: a heavy geometric icon paired
  with an ultra-thin serif creates visual tension. Match stroke weights
  between symbol and wordmark.
- Always provide a reversed (light-on-dark) version: logos appear on dark
  backgrounds frequently — hero sections, dark mode UIs, merchandise. A
  reversed variant is not optional.
- Test against competitors side by side: place the proposed logo next to 3-4
  competitors at the same size. It should be immediately distinguishable in
  silhouette alone.
- Avoid trends with short shelf lives: gradients, drop shadows, and
  hyper-detailed illustrations date quickly. Flat geometric marks and clean
  wordmarks age well.

## Edge Cases

- **Brand name is very long** — for names exceeding 20 characters, prioritize a
  strong icon mark and abbreviate or stack the wordmark. Provide a short-form
  version (initials or acronym) for constrained spaces.
- **Logo must work on busy photographic backgrounds** — supply a version with a
  subtle knockout shape (solid background pill or circle behind the mark) so
  the logo remains legible on varied imagery.
- **Client has no color preference at all** — default to a neutral palette
  (navy/charcoal + one accent color) and present 2-3 accent options. Avoid
  defaulting to blue — it is overused in tech.
- **Logo will be embroidered or engraved** — provide a simplified version with
  no gradients, no strokes thinner than 1mm at production size, and a minimum
  of 3mm letter height.
- **Multiple sub-brands need visual cohesion** — establish a master icon
  system where each sub-brand uses the same structural grid and typeface but
  varies in color or icon detail.

## Cross-References

Delegate related activities by name. Never force-load with `@`.

- See [frontend-design] for applying the logo within UI interfaces.
- See [wireframing] for wireframes that incorporate the brand mark.
