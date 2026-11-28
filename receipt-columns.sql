-- Add receipt tracking fields to existing donations without deleting any records.
alter table public.donations add column if not exists receipt_number text;
alter table public.donations add column if not exists receipt_email_sent_at timestamptz;
create unique index if not exists donations_receipt_number_unique
  on public.donations(receipt_number) where receipt_number is not null;
