-- Harden the Supabase `public` schema for a Django-only deployment.
--
-- Supabase grants `anon` and `authenticated` full access to new tables in the
-- `public` schema by default, and its Data API (PostgREST) can reach them. This
-- project uses Django's ORM only, so those API roles must have no access and
-- every table must have row-level security enabled.
--
-- Django connects with the role in DATABASE_URL (the table owner). That role
-- has BYPASSRLS, so the application keeps working after this script runs.
--
-- Run as the database owner, either in the Supabase SQL editor or with:
--   psql "$DATABASE_URL" -f docs/sql/harden_public_schema.sql
--
-- Re-run this script after adding new models/tables. The ALTER DEFAULT
-- PRIVILEGES statements below stop new tables from being exposed automatically,
-- but row-level security must still be enabled on each new table (the DO block
-- does that for every current table).

begin;

-- Remove all PostgREST/Data API access from the anonymous and logged-in roles.
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;
revoke all on all functions in schema public from anon, authenticated;

-- Enable row-level security on every table. With no policies, this denies all
-- access to roles that do not bypass RLS.
do $$
declare
    tbl record;
begin
    for tbl in
        select c.relname
        from pg_class c
        join pg_namespace n on n.oid = c.relnamespace
        where n.nspname = 'public'
          and c.relkind in ('r', 'p')
    loop
        execute format('alter table public.%I enable row level security', tbl.relname);
    end loop;
end $$;

-- Keep future tables created by Django migrations locked down as well.
alter default privileges for role postgres in schema public
    revoke all on tables from anon, authenticated;
alter default privileges for role postgres in schema public
    revoke all on sequences from anon, authenticated;
alter default privileges for role postgres in schema public
    revoke all on functions from anon, authenticated;

commit;

-- Verification (run separately):
--
-- select tablename, rowsecurity
-- from pg_tables
-- where schemaname = 'public'
-- order by tablename;
--
-- select table_name, grantee, privilege_type
-- from information_schema.role_table_grants
-- where table_schema = 'public'
--   and grantee in ('anon', 'authenticated');
--
-- The first query should show rowsecurity = true for every table and the
-- second should return no rows.
