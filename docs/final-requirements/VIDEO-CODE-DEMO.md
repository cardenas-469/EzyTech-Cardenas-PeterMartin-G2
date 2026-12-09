# Code-Level Demo Script — Placing an Order

**Target length:** 10:30–11:45 (requirement: 8–12 minutes)  
**Video file:** `EzyTech-Cardenas-PeterMartin-G2-Demo-Code.mp4`  
**Core action traced:** a customer places an order for one product.

> Record in VS Code with the editor font at **18–20 px** (or zoom in with `Cmd+=`). Use the deployed site for the action and Supabase for the database view. Do not show `.env`, `DATABASE_URL`, `SECRET_KEY`, or any terminal history containing secrets.

## Before recording

- [ ] Open the deployed site: `https://ezytech-cardenas.onrender.com`.
- [ ] Open the Supabase project → **Table Editor** and **SQL Editor** in separate tabs.
- [ ] Open VS Code at the repository root.
- [ ] Open these files in tabs:
  - `products/templates/products/checkout.html`
  - `products/urls.py`
  - `products/views.py`
  - `products/forms.py`
  - `products/models.py`
  - `accounts/decorators.py` (for the role-check contrast)
- [ ] Open a terminal at the repo root with the virtual environment activated. Do **not** run `cat .env`.
- [ ] Note the current stock of `Pulse Mechanical Keyboard` (currently 15 in `products_product` id 3).
- [ ] Have `docs/final-requirements/DEMO-SQL.sql` open for the query text.

## Run sheet

| Time | Layer | Action |
|---|---|---|
| 0:00–0:25 | Intro | Show the deployed URL and the repository. “I’m tracing one action — placing an order — from the template to the database.” |
| 0:25–1:20 | Template | Open `products/templates/products/checkout.html`. Show the form at lines 47–59: `{% csrf_token %}`, quantity field, Confirm Order button. Explain that the form posts to the checkout URL. |
| 1:20–2:20 | URL + view | Open `products/urls.py` line 10: `checkout/<int:product_id>/ → views.order_checkout`. Open `products/views.py` `order_checkout` around line 83. Explain: `@login_required`; GET renders the form; POST binds `OrderForm`; invalid form redisplays with errors; valid form enters `transaction.atomic()`. |
| 2:20–3:10 | Validation | Open `products/forms.py` `OrderForm` around line 37 and `clean_quantity` around line 51. Explain the server-side rule: quantity must be at least 1 and no greater than `product.stock`. The view re-checks stock after locking the row. |
| 3:10–4:00 | Model | Open `products/models.py` `Product` (line 8) and `Order` (line 47). Point at fields, FKs, `on_delete` rules, and the `CheckConstraint`s: `product_price_positive`, `product_stock_non_negative`, `order_quantity_positive`, `order_total_price_positive`. |
| 4:00–4:50 | Database BEFORE | In Supabase **Table Editor**, open `products_product`; show the keyboard row with `stock = 15`. Open `products_order`; show the existing orders. In **SQL Editor**, run the “PRODUCTS BEFORE” and “ORDERS BEFORE” queries from `DEMO-SQL.sql`. |
| 4:50–6:15 | Live action | In the deployed site, log in as `customer.test` (masked password), open the keyboard, enter quantity `1`, click **Confirm Order**. Show the success message and order number. Keep the address bar visible. |
| 6:15–7:20 | Database AFTER | Refresh Supabase Table Editor. Show the new row in `products_order` (new id, `quantity = 1`, `total_price = 3499.00`, `status = Pending`) and the keyboard stock reduced from 15 to 14. Run the “PRODUCTS AFTER” and “ORDERS AFTER” queries. |
| 7:20–8:20 | ORM query | In the terminal, run the safe shell snippet below. It mirrors the view inside a transaction and rolls back, so the demo does not create a second order. Show the generated `SELECT ... FOR UPDATE`, `INSERT`, and `UPDATE` statements. Then show the order-history `.query` with the two `INNER JOIN`s. |
| 8:20–9:20 | SQL equivalent | In `DEMO-SQL.sql`, read the equivalent SQL comments. Explain: the view uses `select_for_update()` so the product row is locked; the total is computed on the server; the order INSERT and stock UPDATE commit together. |
| 9:20–10:20 | Constraints | In the Supabase SQL Editor, run the constraints query from `DEMO-SQL.sql` (section 4). Point at the PRIMARY KEY, UNIQUE, CHECK, and FK definitions. Optionally run one invalid INSERT from section 6 to show the database rejecting negative stock or a duplicate name. |
| 10:20–11:10 | Cancellation + integrity | Show `products/views.py` `order_cancel` around line 178. Explain the row lock, ownership check, allowed status, and stock restoration. Optionally cancel the new order in the deployed site and show the stock return to 15. |
| 11:10–11:45 | Close | “Keys, constraints, `on_delete`, and the transaction are what keep the data correct. The UI is only one layer; PostgreSQL is the final guarantee.” |

## Safe Django shell snippet (ORM → SQL)

Run this from the repo root with the virtual environment active. It uses the same database as the deployment and rolls back, so it does not keep a second order.

```bash
python manage.py shell
```

```python
from django.db import transaction, connection
from products.models import Product, Order

with transaction.atomic():
    p = Product.objects.select_for_update().get(pk=3)
    print("stock before:", p.stock)

    o = Order.objects.create(
        user_id=3,
        product=p,
        quantity=1,
        total_price=p.price,   # server-computed in the view
    )
    p.stock -= 1
    p.save(update_fields=["stock"])
    print("order id in transaction:", o.id, "stock after:", p.stock)

    # Do not keep the demo row.
    transaction.set_rollback(True)

print("generated SQL:")
for q in connection.queries[-5:]:
    print(q["sql"])
```

Expected output includes:

```sql
BEGIN
SELECT ... FROM "products_product" ... WHERE "products_product"."id" = 3 FOR UPDATE
INSERT INTO "products_order" (...) VALUES (...) RETURNING ...
UPDATE "products_product" SET "stock" = 14 WHERE "products_product"."id" = 3
ROLLBACK
```

Then show the order-history ORM query:

```python
from products.models import Order
qs = Order.objects.select_related("product", "user").filter(user_id=3).order_by("-created_at")
print(qs.query)
```

Expected SQL shape:

```sql
SELECT ... FROM "products_order"
INNER JOIN "accounts_user" ON ("products_order"."user_id" = "accounts_user"."id")
INNER JOIN "products_product" ON ("products_order"."product_id" = "products_product"."id")
WHERE "products_order"."user_id" = 3
ORDER BY "products_order"."created_at" DESC
```

## What the video must visibly prove

- [ ] Template: the HTML form and CSRF token.
- [ ] URL: the checkout route.
- [ ] View: login check, POST handling, form validation, `transaction.atomic()`, `select_for_update()`.
- [ ] Model: Product and Order fields, FKs, constraints, `on_delete`.
- [ ] Database BEFORE: keyboard stock and existing order rows.
- [ ] Database AFTER: new order row and reduced stock.
- [ ] ORM query and equivalent SQL (`SELECT`, `INSERT`, `UPDATE`, JOIN).
- [ ] Keys/constraints/relationships explained.
- [ ] No secrets or `.env` visible.

## Notes for a smooth take

- If the deployed checkout creates an order id that differs from the SQL comment, say “the id shown on screen” instead of a fixed number.
- The Supabase Table Editor can be slow to refresh; use the SQL Editor `select` queries if needed.
- The shell snippet rolls back, so it will not change production data. It may advance the order id sequence; that is harmless.
- If you do not want to cancel the new order on camera, skip the live cancellation and only explain the `order_cancel` code.
- Keep the code font large; scroll so the relevant function and its decorator are both visible.
