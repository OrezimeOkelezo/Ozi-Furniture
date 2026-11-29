-- Ozi Furniture single-vendor commerce schema.
-- Apply once to a NEW/verified Supabase project after reviewing the target database.
create extension if not exists pgcrypto;

create type public.app_role as enum ('customer','staff','admin');
create type public.product_fulfilment as enum ('ready_made','made_to_order','both');
create type public.order_status as enum ('pending','confirmed','in_production','ready_for_dispatch','shipped','delivered','cancelled');
create type public.payment_method as enum ('paystack','flutterwave','pay_on_delivery','bank_transfer');
create type public.payment_status as enum ('pending','processing','paid','failed','refunded','partially_paid');
create type public.payment_purpose as enum ('full','deposit','balance','delivery','cod_collection');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.app_role not null default 'customer',
  created_at timestamptz not null default now(),
  primary key(user_id, role)
);
create table public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  label text default 'Home',
  recipient_name text not null,
  phone text not null,
  address_line text not null,
  city text not null,
  state text not null default 'Delta',
  country text not null default 'Nigeria',
  delivery_zone_id uuid,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  description text,
  sort_order int not null default 0,
  is_active boolean not null default true
);
create table public.products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.categories(id),
  name text not null,
  slug text not null unique,
  description text,
  sku text unique,
  fulfilment public.product_fulfilment not null default 'both',
  price_kobo bigint check (price_kobo is null or price_kobo >= 0),
  compare_at_kobo bigint check (compare_at_kobo is null or compare_at_kobo >= 0),
  requires_quote boolean not null default true,
  is_active boolean not null default false,
  is_featured boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  storage_path text not null,
  alt_text text not null default '',
  sort_order int not null default 0,
  is_primary boolean not null default false
);
create table public.product_variants (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  name text not null,
  sku text unique,
  option_values jsonb not null default '{}'::jsonb,
  price_kobo bigint check (price_kobo is null or price_kobo >= 0),
  is_active boolean not null default true,
  unique(product_id,id)
);
create table public.inventory (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  variant_id uuid,
  quantity_on_hand integer not null default 0 check(quantity_on_hand >= 0),
  quantity_reserved integer not null default 0 check(quantity_reserved >= 0 and quantity_reserved <= quantity_on_hand),
  updated_at timestamptz not null default now(),
  foreign key(product_id,variant_id) references public.product_variants(product_id,id)
);
create unique index inventory_product_level_uq on public.inventory(product_id) where variant_id is null;
create unique index inventory_variant_level_uq on public.inventory(product_id,variant_id) where variant_id is not null;
create table public.inventory_movements (
  id uuid primary key default gen_random_uuid(),
  inventory_id uuid not null references public.inventory(id),
  quantity_delta integer not null,
  reason text not null,
  reference_id uuid,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
create table public.delivery_zones (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  city text,
  state text not null default 'Delta',
  country text not null default 'Nigeria',
  fee_kobo bigint not null default 0 check(fee_kobo >= 0),
  estimated_days_min int,
  estimated_days_max int,
  is_active boolean not null default true
);
alter table public.addresses add constraint addresses_delivery_zone_fk foreign key(delivery_zone_id) references public.delivery_zones(id);
create table public.carts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  updated_at timestamptz not null default now()
);
create table public.cart_items (
  id uuid primary key default gen_random_uuid(),
  cart_id uuid not null references public.carts(id) on delete cascade,
  product_id uuid not null references public.products(id),
  variant_id uuid references public.product_variants(id),
  quantity int not null check(quantity > 0),
  created_at timestamptz not null default now()
);
create unique index cart_items_product_no_variant_uq on public.cart_items(cart_id,product_id) where variant_id is null;
create unique index cart_items_product_variant_uq on public.cart_items(cart_id,product_id,variant_id) where variant_id is not null;
create table public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  user_id uuid not null references auth.users(id),
  address_id uuid references public.addresses(id),
  status public.order_status not null default 'pending',
  payment_method public.payment_method not null,
  currency char(3) not null default 'NGN',
  subtotal_kobo bigint not null check(subtotal_kobo >= 0),
  delivery_fee_kobo bigint not null default 0 check(delivery_fee_kobo >= 0),
  total_kobo bigint not null check(total_kobo >= 0),
  amount_paid_kobo bigint not null default 0 check(amount_paid_kobo >= 0),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  variant_id uuid references public.product_variants(id) on delete set null,
  product_name_snapshot text not null,
  sku_snapshot text,
  variant_snapshot jsonb not null default '{}'::jsonb,
  unit_price_kobo bigint not null check(unit_price_kobo >= 0),
  quantity int not null check(quantity > 0),
  line_total_kobo bigint not null check(line_total_kobo >= 0),
  fulfilment_snapshot public.product_fulfilment not null
);
create table public.custom_order_details (
  order_item_id uuid primary key references public.order_items(id) on delete cascade,
  specifications jsonb not null default '{}'::jsonb,
  quoted_total_kobo bigint check(quoted_total_kobo is null or quoted_total_kobo >= 0),
  deposit_required_kobo bigint check(deposit_required_kobo is null or deposit_required_kobo >= 0),
  production_status text not null default 'awaiting_quote',
  approved_at timestamptz
);
create table public.production_updates (
  id uuid primary key default gen_random_uuid(),
  order_item_id uuid not null references public.order_items(id) on delete cascade,
  status text not null,
  customer_message text not null,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id),
  purpose public.payment_purpose not null,
  method public.payment_method not null,
  provider_reference text unique,
  amount_kobo bigint not null check(amount_kobo > 0),
  status public.payment_status not null default 'pending',
  verified_at timestamptz,
  provider_payload jsonb,
  created_at timestamptz not null default now()
);
create table public.shipments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null unique references public.orders(id),
  carrier text,
  tracking_number text,
  status text not null default 'pending',
  dispatched_at timestamptz,
  delivered_at timestamptz,
  updated_at timestamptz not null default now()
);
create table public.order_status_history (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  old_status public.order_status,
  new_status public.order_status not null,
  note text,
  changed_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id),
  user_id uuid not null references auth.users(id),
  order_item_id uuid not null references public.order_items(id),
  rating int not null check(rating between 1 and 5),
  title text,
  body text,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  unique(order_item_id)
);
create table public.wishlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table public.wishlist_items (
  wishlist_id uuid not null references public.wishlists(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(wishlist_id,product_id)
);
create table public.coupons (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  discount_type text not null check(discount_type in ('fixed','percent')),
  discount_value bigint not null check(discount_value > 0),
  minimum_spend_kobo bigint not null default 0,
  starts_at timestamptz,
  expires_at timestamptz,
  usage_limit int,
  usage_count int not null default 0,
  is_active boolean not null default true
);
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create table public.store_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id),
  action text not null,
  entity_type text not null,
  entity_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.has_role(required_role public.app_role)
returns boolean language sql stable security definer set search_path = ''
as $$ select exists(select 1 from public.user_roles r where r.user_id = (select auth.uid()) and r.role = required_role) $$;
create or replace function public.is_staff_or_admin()
returns boolean language sql stable security definer set search_path = ''
as $$ select public.has_role('staff'::public.app_role) or public.has_role('admin'::public.app_role) $$;
create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = ''
as $$ begin new.updated_at = now(); return new; end $$;
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$ begin
  insert into public.profiles(id,full_name,phone)
  values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''),new.raw_user_meta_data->>'phone')
  on conflict(id) do nothing;
  insert into public.user_roles(user_id,role) values(new.id,'customer'::public.app_role) on conflict do nothing;
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();
create trigger profiles_updated_at before update on public.profiles for each row execute function public.set_updated_at();
create trigger products_updated_at before update on public.products for each row execute function public.set_updated_at();
create trigger orders_updated_at before update on public.orders for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.addresses enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_images enable row level security;
alter table public.product_variants enable row level security;
alter table public.inventory enable row level security;
alter table public.inventory_movements enable row level security;
alter table public.delivery_zones enable row level security;
alter table public.carts enable row level security;
alter table public.cart_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.custom_order_details enable row level security;
alter table public.production_updates enable row level security;
alter table public.payments enable row level security;
alter table public.shipments enable row level security;
alter table public.order_status_history enable row level security;
alter table public.reviews enable row level security;
alter table public.wishlists enable row level security;
alter table public.wishlist_items enable row level security;
alter table public.coupons enable row level security;
alter table public.notifications enable row level security;
alter table public.store_settings enable row level security;
alter table public.audit_logs enable row level security;

create policy "profile owner reads and updates" on public.profiles for select to authenticated using(id = (select auth.uid()) or public.is_staff_or_admin());
create policy "profile owner updates" on public.profiles for update to authenticated using(id = (select auth.uid())) with check(id = (select auth.uid()));
create policy "users read own roles" on public.user_roles for select to authenticated using(user_id = (select auth.uid()) or public.is_staff_or_admin());
create policy "users manage own addresses" on public.addresses for all to authenticated using(user_id = (select auth.uid()) or public.is_staff_or_admin()) with check(user_id = (select auth.uid()) or public.is_staff_or_admin());
create policy "public reads active categories" on public.categories for select to anon,authenticated using(is_active or public.is_staff_or_admin());
create policy "public reads active products" on public.products for select to anon,authenticated using(is_active or public.is_staff_or_admin());
create policy "public reads product images" on public.product_images for select to anon,authenticated using(exists(select 1 from public.products p where p.id=product_id and p.is_active) or public.is_staff_or_admin());
create policy "public reads active variants" on public.product_variants for select to anon,authenticated using((is_active and exists(select 1 from public.products p where p.id=product_id and p.is_active)) or public.is_staff_or_admin());
create policy "staff manage categories" on public.categories for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "staff manage products" on public.products for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "staff manage images" on public.product_images for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "staff manage variants" on public.product_variants for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "users read own cart" on public.carts for select to authenticated using(user_id=(select auth.uid()) or public.is_staff_or_admin());
create policy "users create own cart" on public.carts for insert to authenticated with check(user_id=(select auth.uid()));
create policy "users update own cart" on public.carts for update to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy "users manage own cart items" on public.cart_items for all to authenticated using(exists(select 1 from public.carts c where c.id=cart_id and c.user_id=(select auth.uid())) or public.is_staff_or_admin()) with check(exists(select 1 from public.carts c where c.id=cart_id and c.user_id=(select auth.uid())) or public.is_staff_or_admin());
create policy "users read own orders" on public.orders for select to authenticated using(user_id=(select auth.uid()) or public.is_staff_or_admin());
create policy "users read own order items" on public.order_items for select to authenticated using(exists(select 1 from public.orders o where o.id=order_id and o.user_id=(select auth.uid())) or public.is_staff_or_admin());
create policy "users read own custom order details" on public.custom_order_details for select to authenticated using(exists(select 1 from public.order_items oi join public.orders o on o.id=oi.order_id where oi.id=order_item_id and o.user_id=(select auth.uid())) or public.is_staff_or_admin());
create policy "staff manage custom order details" on public.custom_order_details for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "users read own production updates" on public.production_updates for select to authenticated using(exists(select 1 from public.order_items oi join public.orders o on o.id=oi.order_id where oi.id=order_item_id and o.user_id=(select auth.uid())) or public.is_staff_or_admin());
create policy "staff manage production updates" on public.production_updates for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "users read own payments" on public.payments for select to authenticated using(exists(select 1 from public.orders o where o.id=order_id and o.user_id=(select auth.uid())) or public.is_staff_or_admin());
create policy "users read own shipments" on public.shipments for select to authenticated using(exists(select 1 from public.orders o where o.id=order_id and o.user_id=(select auth.uid())) or public.is_staff_or_admin());
create policy "staff manage shipments" on public.shipments for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "users read own status history" on public.order_status_history for select to authenticated using(exists(select 1 from public.orders o where o.id=order_id and o.user_id=(select auth.uid())) or public.is_staff_or_admin());
create policy "users read published reviews" on public.reviews for select to anon,authenticated using(is_published or user_id=(select auth.uid()) or public.is_staff_or_admin());
create policy "users read own wishlist" on public.wishlists for select to authenticated using(user_id=(select auth.uid()));
create policy "users create own wishlist" on public.wishlists for insert to authenticated with check(user_id=(select auth.uid()));
create policy "users manage own wishlist items" on public.wishlist_items for all to authenticated using(exists(select 1 from public.wishlists w where w.id=wishlist_id and w.user_id=(select auth.uid()))) with check(exists(select 1 from public.wishlists w where w.id=wishlist_id and w.user_id=(select auth.uid())));
create policy "public reads active delivery zones" on public.delivery_zones for select to anon,authenticated using(is_active or public.is_staff_or_admin());
create policy "staff manage delivery zones" on public.delivery_zones for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "users read own notifications" on public.notifications for select to authenticated using(user_id=(select auth.uid()));
create policy "users update own notifications" on public.notifications for update to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy "public reads store settings" on public.store_settings for select to anon,authenticated using(key in ('storefront','contact','policies') or public.is_staff_or_admin());
create policy "staff manage store settings" on public.store_settings for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create policy "staff read audit logs" on public.audit_logs for select to authenticated using(public.has_role('admin'::public.app_role));

-- Intentionally no client insert/update/delete policies on orders, payments, inventory,
-- inventory_movements, coupons, reviews, role assignments or audit logs. Use trusted
-- Edge Functions/service-role operations for checkout, payment verification, stock and moderation.
insert into public.categories(name,slug,sort_order) values
 ('Bedroom','bedroom',1),('Living','living',2),('Wardrobes & Storage','storage',3),
 ('Dining','dining',4),('Kitchen','kitchen',5),('Office','office',6),('Décor','decor',7)
on conflict(slug) do nothing;
insert into public.delivery_zones(name,city,state,fee_kobo) values ('Asaba and nearby areas','Asaba','Delta',0)
on conflict(name) do nothing;
insert into public.store_settings(key,value) values
 ('storefront','{"name":"Ozi Furniture","currency":"NGN","checkout_requires_account":true}'::jsonb),
 ('contact','{"phone":"09155509005","whatsapp":"+2349155509005","email":"orezimeokelezo94@gmail.com","address":"Shop 1 opposite Donlop Junction, before Wazobia Market, Asaba, Delta State, Nigeria"}'::jsonb)
on conflict(key) do nothing;
