# Pitch Deck Speaker Notes — EzyTech

**Target length:** 6:15–6:45 (requirement: 5–7 minutes)  
**Video file:** `EzyTech-Cardenas-PeterMartin-G2-Presentation.mp4`  
**Deck:** `docs/EzyTech-Cardenas-PeterMartin-G2-PitchDeck.pdf`  
**Camera:** webcam picture-in-picture in a corner for the whole video.

> Do not read the slides word for word. Use the notes below as talking points and point at the ERD when you explain it.

## Before recording

- Open the deck in full-screen presentation mode.
- Put the webcam in the top-right or bottom-right corner; do not cover the ERD or the screenshots.
- Close notifications and any window that shows `.env`, `DATABASE_URL`, or `SECRET_KEY`.
- Test the microphone. Record at 1080p if possible.
- Keep a watch or timer visible but out of frame.

## Timing plan

| Slide | Time | Total by end |
|---|---|---|
| 1. Title | 0:00–0:20 | 0:20 |
| 2. Problem | 0:20–0:55 | 0:55 |
| 3. Solution and roles | 0:55–1:30 | 1:30 |
| 4. Core feature | 1:30–2:15 | 2:15 |
| 5–6. Live screenshots | 2:15–2:50 | 2:50 |
| 7. ERD | 2:50–3:45 | 3:45 |
| 8. Data design | 3:45–4:10 | 4:10 |
| 9. Information flow | 4:10–4:40 | 4:40 |
| 10. Technology stack | 4:40–5:05 | 5:05 |
| 11. Verification | 5:05–5:30 | 5:30 |
| 12. Challenges and lessons | 5:30–5:55 | 5:55 |
| 13. Future improvements | 5:55–6:15 | 6:15 |
| 14. Closing | 6:15–6:30 | 6:30 |

---

## Slide 1 — Title (0:00–0:20)

“Good morning. I’m **Cardenas, Peter Martin**, from **Section G2**. This is **EzyTech**, a deployed Django and PostgreSQL e-commerce system for technology products. The live deployment is shown here: **ezytech-cardenas.onrender.com**.”

## Slide 2 — Problem (0:20–0:55)

“The problem is inventory and order tracking for small technology sellers. Stock lives in spreadsheets and chat messages, so two customers can order the same last unit. Orders have no controlled lifecycle, and there is no clear boundary between customers and administrators. The result is overselling, cancelled orders, lost order history, and no audit trail. EzyTech makes the catalog and the order record the single source of truth.”

## Slide 3 — Solution and user roles (0:55–1:30)

“EzyTech is one role-based system. A **customer** can browse and search the catalog, see live stock, place an order, view only their own order history, cancel a pending order, delete a cancelled order, and manage their profile. An **administrator** can create, edit, and delete products, see every customer order, and move orders through the controlled status workflow. Both roles use the same PostgreSQL database, and the whole system is deployed publicly over HTTPS.”

## Slide 4 — Core feature (1:30–2:15)

“The core feature is **Product Catalog and Order Management**. The flow is: browse a product, submit a quantity, validate it against live stock, reserve stock atomically, create the order, and then track or fulfil it. This is the core because it is the only flow that touches all three domain entities — User, Product, and Order — and it exercises the template, URL, view, form, transaction, and database constraints together. A multi-item cart is intentionally out of scope for this release; one product per order is the documented scope.”

## Slides 5–6 — Live screenshots (2:15–2:50)

“These screenshots are from the live Render deployment, not localhost. On the left is the customer catalog with live stock and search. In the middle is checkout, where the quantity is validated against the available stock. On the right is the customer’s own order history with status badges and row actions. The second slide shows the admin dashboard, the all-orders view, and a real validation error: quantity above stock is rejected and no order is created.”

## Slide 7 — ERD (2:50–3:45)

“This is the final domain ERD. There are three entities. **User** has a primary key `id`, unique `username` and `email`, a role restricted to admin or customer, and the profile fields. **Product** has a primary key `id`, a unique `name`, positive price, non-negative stock, and a `created_by` foreign key to User. **Order** has a primary key `id`, a `user_id` foreign key, a `product_id` foreign key, quantity, total price, status, and created date.

The cardinality is: one customer places zero-to-many orders, and each order belongs to exactly one customer. One product can appear in zero-to-many orders, and each order is for exactly one product. One administrator creates zero-to-many products, but a product can exist without an administrator because `created_by` is set to null when that account is deleted.

I designed it as three entities because the business event is a sale: a user buys a product, and the order is the record that connects them. Keeping the order separate preserves history and lets one product appear in many orders.”

## Slide 8 — Data design (3:45–4:10)

“The keys and constraints protect the data. Usernames and e-mails are unique; product names are unique. PostgreSQL check constraints enforce price greater than zero, stock non-negative, quantity at least one, and total price greater than zero. `Order.user` uses `ON DELETE CASCADE`, so a deleted user’s orders go with the account. `Order.product` uses `ON DELETE PROTECT`, so a product with order history cannot be deleted. `Product.created_by` uses `SET NULL`, so deleting an admin does not destroy the catalog. Forms repeat the rules for friendly errors; the database is the final guarantee.”

## Slide 9 — Information flow (4:10–4:40)

“For one checkout, the input is the quantity form on the deployed page. The view requires login, and the form checks that the quantity is between one and the current stock. Processing uses `transaction.atomic()` and `select_for_update()` to lock the product row. Storage makes two changes: an INSERT into `products_order` and an UPDATE to `products_product.stock`. They commit together or neither commits. The outputs are the success message, the order history row, the admin dashboard totals, and the status workflow. Cancellation restores stock exactly once; deleting a cancelled order does not restore it again.”

## Slide 10 — Technology stack (4:40–5:05)

“The stack is deliberately small and production-shaped. The browser talks to a Render web service over HTTPS. Gunicorn runs Django 4.2. Django uses the ORM and migrations against Supabase PostgreSQL. WhiteNoise serves the static files. GitHub `main` is the deployment branch, and Render injects `DATABASE_URL` and `SECRET_KEY` as environment variables. On the security side we have HTTPS redirects, secure cookies, CSRF, role and ownership checks, and the Supabase public schema was hardened by revoking the anonymous and authenticated grants and enabling row-level security.”

## Slide 11 — Verification (5:05–5:30)

“The system was verified in two ways. The automated Django suite has **74 tests**, all passing, covering accounts, catalog CRUD permissions, checkout, stock deduction, cancellation, deletion, status transitions, cross-user access, CSRF, custom error pages, and database constraints. A separate live audit ran **33 checks** against the public URL and all passed, including both role logins, real checkout and stock changes, blocked cross-user access, admin CRUD, static assets, and the custom 404 page. The live health endpoint returns `status: ok`.”

## Slide 12 — Challenges and lessons (5:30–5:55)

“Four challenges shaped the final system. First, Supabase’s pooler does not allow Django’s test runner to create a test database, so tests run on in-memory SQLite while production stays on PostgreSQL. Second, a form check alone could still oversell the last unit, so checkout uses a transaction and row lock plus database checks. Third, authorization needs object-level ownership checks, not just roles, so every order action verifies the owner or admin. Fourth, Supabase grants new public tables to its Data API roles by default, so we revoked those grants, enabled RLS, and kept an idempotent hardening script. The biggest lesson is that a deployed demo is not the same as a correct system; the final checks had to exercise real HTTP flows, real rows, and real role boundaries.”

## Slide 13 — Future improvements (5:55–6:15)

“The next step is a multi-item cart and merged checkout, then a payment gateway and shipping integration. Later: e-mail notifications, password reset, object storage for profile photos, and reviews. Production hardening would add rate limiting, audit logging, analytics, and background workers. These are documented as future work in the Final SDD; the deployed system does not claim them.”

## Slide 14 — Closing (6:15–6:30)

“EzyTech is live at **ezytech-cardenas.onrender.com**. The repository, Final SDD, deployment guide, and test accounts are linked from the README. Thank you — I’m happy to take questions.”

---

## If you run long

Cut in this order:

1. Shorten the screenshot narration to one sentence per image.
2. On the ERD, skip the `created_by` null explanation.
3. On the stack slide, skip the security list; it is repeated in the challenges and verification slides.

Do **not** cut the ERD or the core-feature flow; both are explicit requirements.
