# EzyTech Pitch Deck Source

The final PDF is:

```text
docs/EzyTech-Cardenas-PeterMartin-G2-PitchDeck.pdf
```

The editable source is `docs/pitch-deck/index.html`. Each `<section class="slide">` is one 1280×720 slide (14 total).

## Rebuild the PDF

From the repository root:

```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new \
  --disable-gpu \
  --no-pdf-header-footer \
  --run-all-compositor-stages-before-draw \
  --virtual-time-budget=15000 \
  --print-to-pdf="docs/EzyTech-Cardenas-PeterMartin-G2-PitchDeck.pdf" \
  "file://$PWD/docs/pitch-deck/index.html"
```

Chrome prints the CSS `@page { size: 13.333in 7.5in; }` as a 16:9 PDF.

## Images

The deck uses fresh screenshots from the live deployment, stored in `docs/screenshots/deck/`:

- `01-catalog-deployed-4x3.jpeg`
- `02-checkout-deployed-4x3.jpeg`
- `03-order-history-deployed-4x3.jpeg`
- `04-validation-error-deployed-4x3.jpeg`
- `05-admin-dashboard-deployed-4x3.jpeg`
- `06-admin-orders-deployed-4x3.jpeg`

The `-4x3` files are top-aligned 4:3 crops of the full-page captures so the screenshots stay readable in the 3-up slide layout. The original full-page captures are kept beside them.

## Before editing

- Keep the deck between 10 and 15 slides.
- Keep the title slide’s system name, student name, section, and deployment link.
- Keep the ERD on one slide and readable at 100% PDF zoom.
- Re-capture screenshots only from `https://ezytech-cardenas.onrender.com`, not localhost.
- Do not add passwords, `SECRET_KEY`, or `.env` content to any slide.

## Speaker notes

Use `docs/final-requirements/SPEAKER-NOTES.md` for the 5–7 minute talk track and timing.
