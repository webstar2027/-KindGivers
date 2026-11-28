-- KindGivers campaign image bucket
-- Run in Supabase SQL Editor once. Public read is enabled for campaign photos;
-- uploads still go through the private admin server using the service-role key.
insert into storage.buckets (id, name, public)
values ('campaign-images', 'campaign-images', true)
on conflict (id) do update set public = true;
