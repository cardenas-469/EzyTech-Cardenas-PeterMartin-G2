# Final Requirements Readiness — EzyTech

**Due:** December 14, 2026, 12:59 AM  
**Checked:** December 9, 2026  
**System:** EzyTech — https://ezytech-cardenas.onrender.com  
**Student:** Cardenas, Peter Martin — Section G2

## Verdict

The deployed system and the pitch deck are ready. The only remaining work is **recording three videos** (the presentation must show your face) and **submitting the four links** through the course Google Form.

The assignment text says “GOOGLE FORM LINK HERE”, so the actual form URL is not in the prompt. Use the link posted on the course page; do not guess it.

## Deliverable 1 — System Pitch Deck

| Requirement | Status | Evidence |
|---|---|---|
| 10–15 slides | Ready | 14 slides |
| Title: system, name, section, deployment link | Ready | Slide 1 |
| Problem: who and why it matters | Ready | Slide 2 |
| Solution and user roles | Ready | Slide 3 |
| Core feature and why it is core | Ready | Slide 4 |
| ERD: entities, attributes, PK/FK, cardinality | Ready | Slide 7 |
| Data design, relationships, constraints | Ready | Slide 8 |
| Information flow | Ready | Slide 9 |
| Technology stack | Ready | Slide 10 |
| Screenshots of the deployed system | Ready | Slides 5–6 |
| Challenges and lessons learned | Ready | Slide 12 |
| Future improvements | Ready | Slide 13 |
| PDF file name | Ready | `docs/EzyTech-Cardenas-PeterMartin-G2-PitchDeck.pdf` |

The deck uses fresh screenshots captured from the live Render site on December 9, 2026. No localhost screenshots are used.

## Deliverable 2 — Presentation Video (5–7 minutes)

| Requirement | Status | Notes |
|---|---|---|
| 5–7 minutes | **Pending recording** | Use `SPEAKER-NOTES.md`; total target ≈ 6:20 |
| Face visible for the whole video | **Pending recording** | Webcam picture-in-picture over the slides |
| Explain problem, solution, core feature, ERD, data design | **Pending recording** | Covered by speaker notes |
| Clear audio and ≥720p | **Pending recording** | Record 1080p if possible |
| File name | **Pending** | `EzyTech-Cardenas-PeterMartin-G2-Presentation.mp4` |

## Deliverable 3.1 — User-Level Demo (5–8 minutes)

| Requirement | Status | Notes |
|---|---|---|
| Use deployed system, show URL | **Pending recording** | Use incognito window; show the address bar |
| Log in as each role | **Pending recording** | `admin.test`, `customer.test` (passwords in README) |
| Complete the core feature end to end | **Pending recording** | Catalog → checkout → order history |
| Show Create, Read, Update, Delete | **Pending recording** | Order create/cancel/delete; product create/edit/delete |
| Show a validation error | **Pending recording** | Quantity above stock |
| Show a blocked access attempt | **Pending recording** | Customer opens `/products/add/` → custom 403 |
| File name | **Pending** | `EzyTech-Cardenas-PeterMartin-G2-Demo-User.mp4` |

Use `VIDEO-USER-DEMO.md` for the exact click path and expected results.

## Deliverable 3.2 — Code-Level Demo (8–12 minutes)

| Requirement | Status | Notes |
|---|---|---|
| Trace one core action through every layer | **Pending recording** | Use “place an order” |
| Template → URL/view → model → database | **Pending recording** | Paths and line references are in `VIDEO-CODE-DEMO.md` |
| Show DB records before and after | **Pending recording** | Supabase Table Editor or SQL Editor |
| Show ORM query and equivalent SQL | **Pending recording** | Use the shell snippet and SQL in the runbook |
| Explain keys, constraints, relationships | **Pending recording** | `DEMO-SQL.sql` prints all constraints |
| Readable code/font | **Pending recording** | Zoom editor to 18–20 px; hide terminal secrets |
| File name | **Pending** | `EzyTech-Cardenas-PeterMartin-G2-Demo-Code.mp4` |

## Submission

| Task | Status |
|---|---|
| Pitch deck PDF uploaded and shared | **Pending upload** |
| Presentation video uploaded and shared | **Pending upload** |
| User demo video uploaded and shared | **Pending upload** |
| Code demo video uploaded and shared | **Pending upload** |
| Every link opens in incognito without requesting access | **Pending check** |
| Four links submitted through the course Google Form | **Pending** |
| No passwords, `SECRET_KEY`, or `.env` visible on screen | **Must verify before upload** |

Use `SUBMISSION.md` for the link template and final checks.

## System readiness (already verified)

- Live site: `https://ezytech-cardenas.onrender.com` — HTTP 200 and `/health/` returns `{"status":"ok"}`.
- Render deployment: latest commit on `main` is live.
- Automated tests: 74/74 pass.
- Live deployment audit: 33/33 pass.
- Supabase Data API hardening: 0 `anon`/`authenticated` grants; RLS enabled on 12/12 tables.
- Demo data: 3 products and 4 sample orders; both role accounts work.
- Passwords are in `README.md` for your own use; do not show them on camera.

## Recording checklist

- [ ] Close Slack, Discord, mail, and notifications.
- [ ] Hide or close any terminal showing `.env`, `DATABASE_URL`, or `SECRET_KEY`.
- [ ] Use a 1920×1080 or 1280×720 recording canvas.
- [ ] Test microphone for 10 seconds and listen back.
- [ ] Show the deployment URL in the address bar.
- [ ] Keep your face visible for the entire presentation video.
- [ ] Record one clean take per video; no need to edit if the take is good.
- [ ] Watch each video once before uploading.
- [ ] Upload, set “Anyone with the link can view”, and test in incognito.
