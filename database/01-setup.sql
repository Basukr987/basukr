-- 01-setup.sql - Cosmetics Order Tracker (Phase 1)
-- Paste this whole block into the Supabase SQL Editor and click Run once.
-- It creates ONE table called "orders" for made-up retailer orders.

-- Counter used to make order numbers like ORD-2026-00001 (never reused).
create sequence if not exists orders_order_no_seq;

create table if not exists orders (
  id               uuid primary key default gen_random_uuid(),
  created_at       timestamptz not null default now(),
  order_no         text not null unique
                   default ('ORD-' || to_char(now(), 'YYYY') || '-' ||
                            lpad(nextval('orders_order_no_seq')::text, 5, '0')),
  retailer_name    text not null,
  location         text not null,              -- city or town
  state            text not null,
  brand            text not null,
  product          text not null,
  quantity         integer not null check (quantity > 0),
  order_value      numeric(12,2) not null default 0 check (order_value >= 0),
  amount_received  numeric(12,2) not null default 0 check (amount_received >= 0),
  order_channel    text not null default 'Phone'
                   check (order_channel in ('Phone','WhatsApp','Email','In Person','Other')),
  dispatch_mode    text
                   check (dispatch_mode in ('India Post','Courier','Transport Agency','Direct Delivery','Other')),
  tracking_number  text,
  urgency          text not null default 'Medium'
                   check (urgency in ('Low','Medium','High')),
  status           text not null default 'Open'
                   check (status in ('Open','In progress','Resolved')),
  notes            text
);

-- Row Level Security: anyone with the link may read, add and update. No delete.
alter table orders enable row level security;

drop policy if exists "orders_select" on orders;
drop policy if exists "orders_insert" on orders;
drop policy if exists "orders_update" on orders;

create policy "orders_select" on orders for select
  to anon, authenticated using (true);
create policy "orders_insert" on orders for insert
  to anon, authenticated with check (true);
create policy "orders_update" on orders for update
  to anon, authenticated using (true) with check (true);

-- Permissions (new Supabase projects need these, or the website gets "permission denied").
grant select, insert, update on orders to anon, authenticated;
grant usage, select on sequence orders_order_no_seq to anon, authenticated;
