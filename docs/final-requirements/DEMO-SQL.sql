-- EzyTech code-level demo queries (Supabase SQL Editor or psql)
-- Use these BEFORE and AFTER placing an order in the deployed site.
-- These are read-only except the commented constraint tests, which are rolled back.

-- ---------------------------------------------------------------------------
-- 1. PRODUCTS BEFORE / AFTER
-- ---------------------------------------------------------------------------
select id, name, price, stock
from public.products_product
order by id;

-- ---------------------------------------------------------------------------
-- 2. ORDERS BEFORE / AFTER
-- ---------------------------------------------------------------------------
select o.id,
       u.username,
       p.name as product,
       o.quantity,
       o.total_price,
       o.status,
       o.created_at
from public.products_order o
join public.accounts_user u on u.id = o.user_id
join public.products_product p on p.id = o.product_id
order by o.id;

-- ---------------------------------------------------------------------------
-- 3. THE NEW ORDER (replace 6 with the id shown after checkout)
-- ---------------------------------------------------------------------------
select o.id,
       o.user_id,
       o.product_id,
       o.quantity,
       o.total_price,
       o.status,
       o.created_at
from public.products_order o
where o.id = 6;

-- ---------------------------------------------------------------------------
-- 4. KEYS, CHECKS, FOREIGN KEYS, AND DELETE RULES
--    pg_get_constraintdef shows UNIQUE, CHECK, PRIMARY KEY, FK and ON DELETE.
-- ---------------------------------------------------------------------------
select conrelid::regclass as table_name,
       conname,
       pg_get_constraintdef(oid) as definition
from pg_constraint
where conrelid in ('public.products_product'::regclass,
                   'public.products_order'::regclass,
                   'public.accounts_user'::regclass)
order by table_name, conname;

-- ---------------------------------------------------------------------------
-- 5. COLUMNS AND NULLABILITY
-- ---------------------------------------------------------------------------
select table_name, column_name, data_type, is_nullable, column_default
from information_schema.columns
where table_schema = 'public'
  and table_name in ('accounts_user', 'products_product', 'products_order')
order by table_name, ordinal_position;

-- ---------------------------------------------------------------------------
-- 6. PROOF THAT THE DATABASE REJECTS BAD DATA
--    Run each block separately. The INSERT should fail with a constraint error.
--    No row is kept.
-- ---------------------------------------------------------------------------

-- Negative stock: expected product_stock_non_negative violation.
begin;
insert into public.products_product (name, description, price, stock, created_at)
values ('Invalid Negative Stock', 'constraint demo', 100.00, -1, now());
rollback;

-- Duplicate product name: expected products_product_name_key unique violation.
begin;
insert into public.products_product (name, description, price, stock, created_at)
values ('AeroBook 14 Laptop', 'duplicate demo', 100.00, 1, now());
rollback;

-- Delete a product that has orders: expected FK violation because Order.product
-- uses ON DELETE PROTECT. Do not commit.
begin;
delete from public.products_product where id = 1;
rollback;

-- ---------------------------------------------------------------------------
-- 7. WHY THE ORM QUERY LOOKS THE WAY IT DOES
-- ---------------------------------------------------------------------------
-- The checkout view effectively runs:
--
--   SELECT ... FROM products_product WHERE id = %s FOR UPDATE;
--   INSERT INTO products_order
--       (user_id, product_id, quantity, total_price, status, created_at)
--   VALUES (%s, %s, %s, %s, 'Pending', now());
--   UPDATE products_product
--   SET stock = stock - %s
--   WHERE id = %s;
--
-- The order history view effectively runs:
--
--   SELECT ... FROM products_order
--   INNER JOIN products_product ON ...
--   INNER JOIN accounts_user ON ...
--   WHERE products_order.user_id = %s
--   ORDER BY products_order.created_at DESC;
--
-- select_related('product', 'user') turns the two JOINs into one query
-- instead of one query per row.
