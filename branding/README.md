# PixelQubed plugin branding

**Writing a README or user documentation? Read [README-GUIDE.md](README-GUIDE.md).** This page covers the art.

**Approved by the owner on 2026-12-08.** This folder is the design standard for every PixelQubed plugin, present and
future: a new plugin starts with an entry in the manifest and a README that follows the guide. Extension Manager is the
reference implementation.

## Identity

The family is recognised by its form rather than by a large logo: a dark rounded surface, one accent per product, a
line icon in a tinted tile, a short pixel field at the banner's edge, and the small four-pixel mark from
pixelqubed.github.io beside the name PixelQubed. PixelQubed is the only creator identity.

| Role | Colour |
| --- | --- |
| Surface, top to bottom | `#17141F` → `#0F0D16` |
| Icon tile | `#201A2E` |
| Text | `#F4EFF8` |
| Muted text | `#BEB5CC` |
| Neutral badge | `#3B3350` |
| Support badge only | Ko-fi coral `#FF5E5B` |

| Product | Accent | Title | Muted text | Icon on tile |
| --- | --- | --- | --- | --- |
| Extension Manager | Iris `#8E7CF0` | 10.94 : 1 | 6.29 : 1 | 3.40 : 1 |
| Wide Mode | Teal `#2CC5B0` | 9.68 : 1 | 5.57 : 1 | 4.69 : 1 |
| Status Bar | Amber `#E5A93F` | 9.45 : 1 | 5.44 : 1 | 4.73 : 1 |
| Configurator | Sky `#46A8F0` | 10.19 : 1 | 5.86 : 1 | 4.11 : 1 |

Contrast is the WCAG ratio at the strongest point of each glow (2026-12-08). Text needs 4.5 : 1, icons 3 : 1.

Type is Segoe UI (semibold names, regular descriptions) with Cascadia Code for the small label above a name.

## Assets

| File in `assets/<slug>/` | Size | Use |
| --- | --- | --- |
| `banner.svg` | 840 × 112 | Once, first line of the product's README. Below 600 px it drops the tagline and enlarges the name |
| `card.svg` | 264 × 64 | A link to the product, three to a row. Used by "More from PixelQubed" |
| `icon.svg` | 44 × 44 | The product mark on its own |
| `divider.svg` | 840 × 2 | Decoration, at most once on a page. The generated footer includes it |

Each card has a 2 px clear margin, so cards placed side by side do not touch. They wrap on narrow screens.

Published READMEs load these files from this repository's `main`. Do not rename or move them, and push this repository
before pushing a README that uses new art.

## Building

[products.json](products.json) is the only place a product is described. On Windows:

```powershell
pwsh -NoProfile -File branding/Build-BrandAssets.ps1
```

This writes `assets/` and the README footers in `snippets/`. Text becomes outlines, so no font is needed to view it,
and the build fails if a line is too long. `-Check` writes nothing and fails if the committed output is out of date.

### Adding a product

Add an entry to `products.json`, build, look at the result and commit it:

| Field | Meaning |
| --- | --- |
| `slug` | Repository name; also the asset folder |
| `name`, `package`, `repository` | Display name, npm package, canonical URL |
| `status` | `released` or `unreleased`. Only released products are advertised in other READMEs |
| `accent` | One `#RRGGBB` colour, distinct from the others, meeting the contrast figures above |
| `tagline` | One sentence for the banner |
| `summary` | A few words for the card |
| `glyph`, `glyphOffset` | One path on a 24-unit grid, drawn with a 1.7 stroke; the offset centres it optically |

A new product or a change of status changes the footers: update the "More from PixelQubed" block in the other READMEs
at their next documentation change.
