create table if not exists public.campaigns (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  category text not null default 'Community',
  summary text not null default '',
  story text not null default '',
  image_url text not null default '',
  goal numeric(12,2) not null default 0,
  featured boolean not null default false,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.donations (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  donor_name text not null default 'Anonymous',
  donor_email text,
  amount numeric(12,2) not null,
  currency text not null default 'USD',
  tx_ref text unique not null,
  flutterwave_transaction_id text,
  payment_status text not null default 'pending',
  anonymous boolean not null default false,
  receipt_number text unique,
  receipt_email_sent_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists donations_campaign_idx on public.donations(campaign_id);
create index if not exists campaigns_published_idx on public.campaigns(published, created_at desc);
-- Backend uses service-role access. Do not expose service role key in browser.

-- AI/contact assistant escalations (private admin inbox)
create table if not exists public.support_requests (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  topic text not null default 'General question',
  message text not null,
  status text not null default 'open',
  created_at timestamptz not null default now()
);
create index if not exists support_requests_created_idx on public.support_requests(created_at desc);

-- Safe additive update for existing databases: preserve existing donation rows.
alter table public.donations add column if not exists donor_email text;

-- Safe additive update for donation receipts on existing databases.
alter table public.donations add column if not exists receipt_number text;
alter table public.donations add column if not exists receipt_email_sent_at timestamptz;
create unique index if not exists donations_receipt_number_unique on public.donations(receipt_number) where receipt_number is not null;
