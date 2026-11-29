# Ozi Furniture

A mobile-first, single-vendor furniture storefront for Ozi Furniture. The visual direction is editorial and product-led: warm neutrals, restrained forest-green accents, considered typography and clear furniture photography rather than generic AI-template effects.

## Existing storefront
- Responsive catalogue and category filters
- Product search and browser-persisted enquiry bag
- WhatsApp enquiries for products and made-to-order projects
- Phone, email and shop-address contact links
- Product photographs are illustrative concepts unless replaced with actual workshop/product photography

## Supabase commerce database foundation
The first migration is `supabase/migrations/202611290001_initial_schema.sql`. It defines customer profiles and roles, categories, products, images, variants, inventory, carts, addresses, delivery zones, orders and immutable item snapshots, custom-furniture quotations/deposits, payment ledger, production updates, shipments, reviews, wishlists, coupons, notifications, store settings and audit logs.

**Live database status:** No Ozi-specific Supabase project was found in the connected account. The migration has been committed to this feature branch but has NOT been applied to a live database. Do not apply it to an unrelated project or reset an existing database.

### To activate the database
1. Create/select a dedicated Supabase project for Ozi Furniture.
2. Review and apply the migration once to that project.
3. Enable email/password authentication and configure the deployed Netlify URL and local redirect URLs.
4. Keep the Supabase service-role key exclusively in Supabase Edge Function secrets. Never put it in browser code.
5. Bootstrap the first admin by inserting the verified account UUID into `public.user_roles` with role `admin` using the Supabase SQL Editor as project owner.
6. Add actual product records, verified prices (integer kobo), product photography, variants and opening inventory.
7. Configure delivery fees by zone. The initial Asaba zone is seeded with a zero fee placeholder that must be updated before checkout.
8. Configure Paystack or Flutterwave only through Edge Function secrets. Payment callbacks and webhooks must be implemented and tested before accepting live online payments.

## Security and business rules
- Passwords remain managed by Supabase Auth.
- Public catalogue policies expose active products only.
- Customer policies scope addresses, carts, orders, order details, payments, shipments, notifications and wishlists to the signed-in customer.
- Orders, payments, inventory mutations, role assignments, coupon redemption, reviews and audit writes are intentionally not client-writable. Trusted Edge Functions must validate the signed-in user, recalculate prices from the database, reserve stock atomically, create immutable order snapshots, and verify provider payments before marking an order paid.
- Never trust prices, totals, stock quantities or payment-success claims sent by the browser.
- Custom furniture deposits must be based on an approved quotation, not a hard-coded percentage.
- Pay-on-delivery collection must be recorded by authorized staff.

## Local development
Open `index.html` in a browser. The existing static storefront requires no build step.

## Deployment
Connect the repository to Netlify with the repository root as the publish directory. The existing storefront and WhatsApp enquiry flow can deploy independently. Account-based checkout, order management and online payments still require the dedicated Supabase project, secure Edge Functions and payment-provider configuration above.
