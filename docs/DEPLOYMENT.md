# EzyTech Deployment Guide (PD4)

This guide describes the production deployment used for Project Development 4:
Django 4.2 on **Render** (Gunicorn + WhiteNoise) with a hosted **PostgreSQL**
database (Supabase). The same configuration works on Railway or any host that
provides a `DATABASE_URL`, a `PORT`, and environment variables.

## 1. Hosted PostgreSQL (Supabase)

1. Sign in at <https://supabase.com> and create a project (free plan).
2. Open **Project Settings → Database** and copy the **Session pooler**
   connection string. It looks like:
   ```
   postgresql://postgres.<project-ref>:<password>@aws-0-<region>.pooler.supabase.com:5432/postgres?sslmode=require
   ```
3. Keep the password safe. It becomes the `DATABASE_URL` environment variable;
   it must never be committed to the repository.

Django's test runner still uses in-memory SQLite because Supabase's pooler does
not allow `CREATE DATABASE`. The deployed application itself always uses the
hosted PostgreSQL database.

## 2. Render web service

1. Sign in at <https://render.com> with GitHub and choose **New → Web Service**.
2. Connect the repository
   `https://github.com/cardenas-469/EzyTech-Cardenas-PeterMartin-G2` and select
   the **`main`** branch.
3. Use these settings:

   | Setting | Value |
   |---|---|
   | Runtime | Python 3 |
   | Build Command | `./build.sh` |
   | Start Command | `gunicorn config.wsgi:application --workers 2 --timeout 120` |
   | Health Check Path | `/health/` |
   | Instance type | Free |

   `render.yaml` in the repository declares the same service, so the **New →
   Blueprint** flow can also be used.

4. Add the environment variables:

   | Key | Value |
   |---|---|
   | `DEBUG` | `False` |
   | `SECRET_KEY` | a long random value (Render can generate it) |
   | `DATABASE_URL` | the Supabase session-pooler URL with `?sslmode=require` |
   | `ALLOWED_HOSTS` | `<service-name>.onrender.com` |
   | `CSRF_TRUSTED_ORIGINS` | `https://<service-name>.onrender.com` |

   `RENDER_EXTERNAL_HOSTNAME` is supplied automatically by Render, and the
   settings module adds it to `ALLOWED_HOSTS` and `CSRF_TRUSTED_ORIGINS` as a
   safety net. Do not commit any of these values.

5. Deploy. The build script installs `requirements.txt`, runs
   `collectstatic`, and applies `migrate` to the hosted database.
6. In the Render shell (or a local shell with the production `DATABASE_URL`),
   create the demo accounts, products, and sample orders:
   ```bash
   python manage.py seed_demo
   ```
   This is idempotent and creates the accounts listed in the README.

## 3. Production settings applied

- `DEBUG=False` on the deployed service.
- `SECRET_KEY` and `DATABASE_URL` come from environment variables only.
- `ALLOWED_HOSTS` and `CSRF_TRUSTED_ORIGINS` include the Render domain.
- WhiteNoise serves `/static/` after `collectstatic`; `STATIC_ROOT` is
  `staticfiles/`.
- Gunicorn is the production server; `runserver` is never used on Render.
- HTTPS redirects, secure cookies, HSTS, `X-Content-Type-Options`, and
  `X-Frame-Options: DENY` are enabled automatically when `DEBUG=False`.
- Custom `403.html`, `404.html`, and `500.html` pages are registered as
  handlers, so invalid URLs never show a debug page.
- `/health/` checks the database connection and is exempt from the HTTPS
  redirect so the platform health check succeeds.

## 4. Verification checklist

```bash
# Public HTTPS page, no hosting login required
curl -I https://<service-name>.onrender.com/

# Custom 404 page
curl -I https://<service-name>.onrender.com/this-page-does-not-exist

# Admin/static assets
curl -I https://<service-name>.onrender.com/static/admin/css/base.css
```

Then, in a private/incognito window:

1. Log in as the customer and place an order.
2. Log in as the admin and update the order status.
3. Confirm the custom 404 page for an invalid URL.
4. Confirm profile editing still works.

### Live verification result (12/07/2026)

The deployed site at <https://ezytech-cardenas.onrender.com> was audited end to
end. All 33 checks passed:

- HTTPS page loads without a hosting-platform login.
- `GET /health/` returns `{"status": "ok"}` with HTTP 200.
- Anonymous catalog access redirects to `/login/`.
- Customer login, catalog, profile, checkout, cancellation, and deletion work.
- Checkout rejects quantities above stock and creates no order.
- Valid checkout creates an order and reduces stock; cancellation restores it.
- Cross-user order detail and cancellation attempts are blocked.
- CSRF protection rejects tokenless POST requests.
- Admin login, product CRUD, order status updates, and the Django admin work.
- A product with order history cannot be deleted.
- WhiteNoise serves `/static/admin/css/base.css` with HTTP 200.
- An invalid URL returns the custom EzyTech 404 page with HTTP 404.
- Supabase Data API roles (`anon`, `authenticated`) cannot read any Django
  table: all grants are revoked and row-level security is enabled on every
  table in `public`.

The test accounts are listed in the README and in the Final SDD
(`docs/EzyTech-Cardenas-PeterMartin-G2-SDD.pdf`).

## 5. Supabase Data API hardening

Supabase creates an `anon` and an `authenticated` role for its Data API
(PostgREST) and, by default, grants them full access to every new table in the
`public` schema. The application only uses Django's ORM, so those API roles must
never reach the Django tables. Supabase's security advisor flags the default
setup with two critical alerts:

- `rls_disabled_in_public` – "Table publicly accessible"
- `sensitive_columns_exposed` – "Sensitive data publicly accessible"

The fix is the idempotent script
[`docs/sql/harden_public_schema.sql`](sql/harden_public_schema.sql). It:

- revokes all table, sequence, and function privileges from `anon` and
  `authenticated`;
- enables row-level security on every table in `public` (no policies are
  needed, because Django's database role has `BYPASSRLS`);
- revokes the default privileges so tables created by future migrations are
  not exposed automatically.

Run it as the database owner, in the Supabase SQL editor or from a shell:

```bash
psql "$DATABASE_URL" -f docs/sql/harden_public_schema.sql
```

Re-run it after adding new models. Django's role is the table owner and has
`BYPASSRLS`, so logins, checkout, and admin actions are unaffected. Verify with:

```sql
select tablename, rowsecurity
from pg_tables
where schemaname = 'public'
order by tablename;

select table_name, grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and grantee in ('anon', 'authenticated');
```

The first query must show `rowsecurity = true` for every table, and the second
must return no rows. The advisor alerts clear after its next scan.

## 6. Keep-alive (free tier)

Free Supabase projects pause after a week without database activity, and free
Render services sleep after inactivity. The deployed project keeps both awake
with a daily Supabase `pg_cron` job that calls the health endpoint through
`pg_net`:

```sql
create extension if not exists pg_cron;
create extension if not exists pg_net;

select cron.schedule(
  'ezytech-keepalive',
  '17 2 * * *',
  $$select net.http_get(
      'https://ezytech-cardenas.onrender.com/health/',
      timeout_milliseconds := 60000
  )$$
);
```

Verify it with:

```sql
select jobid, jobname, schedule, active
from cron.job
where jobname = 'ezytech-keepalive';

select status_code, content, error_msg
from net._http_response
order by id desc
limit 5;
```

The job is only a convenience for the course demo; the application does not
depend on it.

## 7. Notes and limitations

- Render's free filesystem is ephemeral. Profile photo uploads work while the
  instance runs but are lost after a redeploy/restart. Moving media to
  Supabase Storage or another object store is listed as future work in the SDD.
- Free services sleep after inactivity; the first request after a sleep can be
  slow. Open the site before submitting or demonstrating it.
- If the database connection fails, check that the Supabase project is active
  and that `DATABASE_URL` uses the session pooler with `sslmode=require`.
