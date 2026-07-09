-- Schema for kyle-calls.html
-- Run this in your Supabase project's SQL editor (Database > SQL Editor > New query)
-- before plugging your project's URL/anon key into kyle-calls.html.

create extension if not exists pgcrypto;

create table if not exists batches (
  id uuid primary key default gen_random_uuid(),
  name text,
  total_contacts integer,
  uploaded_at timestamptz not null default now()
);

create table if not exists contacts (
  id uuid primary key default gen_random_uuid(),
  batch_id uuid references batches(id) on delete cascade,
  business_name text not null,
  phone_number text,
  license_issue_date date,
  city text,
  status text not null default 'uncalled',
  attempts integer not null default 0,
  last_called_at timestamptz,
  is_follow_up boolean not null default false,
  is_warm_lead boolean not null default false,
  notes text,
  contact_name text,
  quote_amount numeric
);

create table if not exists call_logs (
  id uuid primary key default gen_random_uuid(),
  contact_id uuid references contacts(id) on delete cascade,
  called_at timestamptz not null default now(),
  outcome text,
  contact_name text,
  notes text
);

create index if not exists idx_contacts_batch_id on contacts(batch_id);
create index if not exists idx_call_logs_contact_id on call_logs(contact_id);

-- The app talks to Supabase directly from the browser with the anon key and has
-- no auth layer, so RLS policies must allow the anon role full access — same
-- trust model as the original page. Anyone with the URL/key can read/write data.
alter table batches enable row level security;
alter table contacts enable row level security;
alter table call_logs enable row level security;

create policy "anon full access" on batches for all to anon using (true) with check (true);
create policy "anon full access" on contacts for all to anon using (true) with check (true);
create policy "anon full access" on call_logs for all to anon using (true) with check (true);
