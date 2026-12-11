# Ozi Furniture

A responsive, Supabase-connected furniture storefront for Ozi Furniture, based in Asaba, Delta State, Nigeria.

## Customer experience

- Editorial, mobile-responsive furniture catalogue with category filters and search.
- Active products, images, categories and stock load from Supabase. Existing visual catalogue remains a fallback until actual product records are entered.
- Customer registration, email/password sign-in and persistent sessions.
- Shopping bag, authenticated checkout, delivery address capture and pay-on-delivery order creation.
- Customer order history.
- Custom furniture enquiry form and WhatsApp handoff.
- Direct phone, WhatsApp, email and shop address links.

## Admin

The admin panel is available from the account dialog after the owner account is assigned the `admin` role.

1. Register the owner's account on the website. Email confirmation depends on the Supabase Auth project setting. The owner preference is to disable mandatory email confirmation in Supabase Dashboard → Authentication → Providers → Email → Confirm email. This project-level setting is not changed by the website code.
2. In Supabase Dashboard → Authentication → Users, copy the owner's UUID.
3. In SQL Editor, run the following after replacing the placeholder with that exact UUID:

```sql
insert into public.user_roles(user_id, role)
values ('REPLACE-WITH-OWNER-USER-UUID', 'admin')
on conflict do nothing;
```

Never expose role assignment on the public website.

## Supabase and security

The project configuration is in `supabase/config.js` and the client in `supabase/client.js`. The browser uses only the publishable key. Never place a service-role key, payment secret or webhook secret in frontend files or Git.

The database includes profiles/roles, addresses, categories, products/images/variants, inventory, carts, delivery zones, orders and item snapshots, custom order details, payments, shipments, order history, reviews, wishlists, coupons, notifications and audit logs.

The `place_cod_order` checkout RPC calculates prices from the database, checks/reserves stock, verifies delivery-zone availability, writes order snapshots and a pending pay-on-delivery payment, then clears the cart. It does not accept client-calculated totals.

## Current operating limitations

- Pay-on-delivery order creation is implemented. Payment remains pending until collection is confirmed by an authorized operator.
- Online card payments are not enabled. They require a Paystack or Flutterwave merchant account, server-side secret keys, initialization and verified webhooks.
- Custom-furniture enquiries use WhatsApp quotation. Dedicated quote approval, deposit and balance screens still need implementation.
- Enter actual product prices, genuine product photos and accurate stock before public online ordering. Fallback imagery is illustrative, not proof of completed jobs or available stock.
- The seeded Asaba delivery zone has a placeholder fee of zero. Set the actual agreed fee before accepting orders.

## Netlify deployment

Static site: publish directory is the repository root and no build command is needed. The feature branch uses Netlify Deploy Preview. Review the pull request before merging; then confirm the production branch and domain in Netlify.

Set Supabase Auth Site URL and allowed redirect URLs to the production domain before opening customer registration.

## Run locally

Serve the repository root with a static HTTP server. ES modules may not work when opening the HTML directly from a `file://` URL.
