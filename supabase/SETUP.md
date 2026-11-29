# Ozi Furniture Supabase setup

A dedicated Supabase project has been created for Ozi Furniture.

- Project ref: `evdvewglycznczboajrj`
- Region: `eu-west-1`
- API URL: `https://evdvewglycznczboajrj.supabase.co`
- Browser key: publishable key only (stored in `config.js`).

## Database applied

The initial database migration has been applied to the dedicated project. It includes customer profiles and roles, addresses, categories, products and images, variants, inventory, carts, delivery zones, orders and immutable order-item snapshots, custom-order details, payments, shipments, status history, reviews, wishlists, coupons, notifications and audit logs.

Additional migrations added product-image storage and tightened function privileges. The Asaba delivery zone and starter product categories are seeded.

## Important launch safeguards

- Do not add a service-role key to frontend code or commit it to GitHub.
- The browser must never set trusted product prices, order totals, stock counts or payment success.
- Checkout must be implemented as a server-side Edge Function/RPC that re-reads prices, validates stock and calculates delivery before creating an order.
- Paystack/Flutterwave must be verified server-side using signed webhooks before an order is marked paid.
- Pay-on-delivery must be recorded as unpaid until staff confirms collection.
- Custom-furniture deposits must be set from the agreed quotation, not a hard-coded percentage.
- Configure Supabase Auth email templates and redirect URLs for the production domain before opening registration.
- Assign the first administrator through a trusted server-side/admin-only operation. Never let a public signup choose its own role.

## Frontend client

Use `supabase/client.js` from JavaScript modules. The key in `config.js` is a publishable browser key, not a secret. Keep all privileged operations on the server.

## Current status

Database foundation is deployed. This does not yet mean checkout, online payment, account pages or admin operations are live. Those require the application integration and payment-provider credentials/configuration.
