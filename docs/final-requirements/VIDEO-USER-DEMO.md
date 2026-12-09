# User-Level Demo Script — EzyTech

**Target length:** 7:00–7:45 (requirement: 5–8 minutes)  
**Video file:** `EzyTech-Cardenas-PeterMartin-G2-Demo-User.mp4`  
**System:** https://ezytech-cardenas.onrender.com  
**Accounts:** `customer.test` and `admin.test`; passwords are in `README.md` (do not show them on screen).

> Record in an **incognito/private window**. Keep the address bar visible so the deployment URL is on screen. Do not open DevTools, `.env`, or a terminal during this video.

## Before recording

- [ ] Open an incognito window and load `https://ezytech-cardenas.onrender.com/login/`.
- [ ] Wait for Render to wake up; the first load may be slow.
- [ ] Close notifications and unrelated tabs.
- [ ] Prepare a second incognito window or be ready to log out and back in.
- [ ] Check the current stock of **Pulse Mechanical Keyboard** (currently 15) and **Nova Wireless Mouse** (currently 24). Stock values may change; say the number you see.
- [ ] Do not display the password fields in a close-up. Typing is masked; never paste a password into a visible text field.

## Run sheet

| Time | Action | What to say / show |
|---|---|---|
| 0:00–0:15 | Open the deployed URL in incognito. Point at the address bar. | “This is the deployed EzyTech system on Render. I’m using a private window, not localhost.” |
| 0:15–0:45 | Log in as `customer.test`. | “I’m signing in as a customer. The login goes to the customer dashboard.” Do not show the password. |
| 0:45–1:20 | Open **Products**. Search for `mouse` (or `keyboard`). Clear the search. | “The catalog is the read side of the core feature. Search filters by name and description, and each card shows live price and stock.” |
| 1:20–2:00 | Open **Order now** for the keyboard. Enter quantity `999`. Click **Confirm Order**. | “First, a validation error: I’m asking for more than the available stock. The server rejects it and no order is created.” Show the red message and `Only N item(s) available in stock.` |
| 2:00–2:45 | Change quantity to `1`, click **Confirm Order**. | “Now a valid order. The quantity is within stock, so the order is created and stock is reduced atomically.” Show the success message and order number. |
| 2:45–3:15 | Open **My Orders**. Point at the new order and its status **Pending**. | “The new order appears in the customer’s own history. This is the read side of the order record.” |
| 3:15–3:50 | Open the new order detail. Click **Cancel order** (confirm if prompted). | “The customer can cancel a pending order. Cancellation changes the status to Cancelled and restores the stock exactly once.” Show the success message and Cancelled badge. |
| 3:50–4:20 | Return to **My Orders**. Open the cancelled order and delete it (confirm). | “A cancelled order can be deleted. Because cancellation already restored the stock, deletion must not restore it a second time.” Show the order disappearing. |
| 4:20–4:50 | While still logged in as customer, type `/products/add/` in the address bar. | “This is a blocked access attempt. A customer cannot reach the admin product form. The custom 403 page is shown, not a Django debug page.” Show the 403 page. |
| 4:50–5:20 | Go back, log out, log in as `admin.test`. | “Now I’ll show the administrator role. The admin lands on the store overview with products, order counts, low stock, and confirmed sales.” |
| 5:20–6:10 | **Add product**: name `Demo Headset`, description `Wireless demo headset`, price `1499.00`, stock `5`. Save. | “Create: the administrator adds a product. It appears in the catalog immediately.” |
| 6:10–6:40 | Open the new product, **Edit** price to `1599.00` and stock to `6`. Save. | “Update: the same validation rules apply to edits. The catalog reflects the new price and stock.” |
| 6:40–7:05 | Open **Demo Headset**, click **Delete**, confirm. | “Delete: this product has no orders, so it can be deleted. Products with order history are protected by the foreign key.” |
| 7:05–7:30 | Open **All Orders**. Update a **Pending** order to **Confirmed** using the status form. | “The administrator controls the lifecycle. Only allowed transitions are offered: Pending to Confirmed, Shipped, or Completed.” Save and show the new badge. |
| 7:30–7:45 | Return to the dashboard. Point at the deployment URL one last time. | “That is the full core feature: create, read, update, and delete across the customer and administrator roles, on the deployed system.” |

## What the video must visibly prove

- [ ] The URL is `https://ezytech-cardenas.onrender.com` (not localhost).
- [ ] Customer login and customer dashboard.
- [ ] Catalog read/search and live stock.
- [ ] **Create:** a valid order.
- [ ] **Read:** order history and order detail.
- [ ] **Update:** cancel the pending order; admin updates an order status.
- [ ] **Delete:** delete the cancelled order; delete an unused product.
- [ ] **Validation error:** quantity above stock is rejected, no order created.
- [ ] **Blocked access:** customer gets the custom 403 page for `/products/add/`.
- [ ] Admin product create, edit, and delete.
- [ ] No password, `SECRET_KEY`, or `.env` is shown.

## Recovery if something goes wrong

- **Order button says out of stock:** use another product with positive stock, or reduce the quantity.
- **The page is slow:** wait for Render; do not reload repeatedly.
- **The new order is not first:** it is sorted newest first; point at the top row.
- **Cancel/delete button is missing:** confirm the order is still **Pending** (cancel) and then **Cancelled** (delete).
- **Product delete is blocked:** that product has order history. Use the `Demo Headset` you created, not one of the seeded products.
- **The custom 403 page does not appear:** make sure you are still logged in as the customer, then open `/products/add/` directly.
