# KindGivers website — corrected deployment package

This project is a Node.js/Express web service with a public website in `public/`, server-side payment/admin APIs in `server.js`, and Supabase schema in `schema.sql`.

## Folder map
- `public/index.html`: homepage and donation modal
- `public/styles.css`: shared site styles (responsive rules corrected and braces balanced)
- `public/app.js`: campaign cards, campaign links, donation form, payment-return messaging
- `public/contact.html`, `public/contact.css`, `public/contact.js`: Contact page and free preset-response support assistant
- `public/admin.html`, `public/admin.css`, `public/admin.js`: private admin UI
- `public/assets/`: logo assets
- `server.js`: API server; serves the `public` folder, admin endpoints, payment checkout/verification and support form
- `schema.sql`: Supabase tables
- `.env.example`: required/optional server environment variables
- `render.yaml`: Render Blueprint for a Node Web Service

## Render deployment (important)
Do **not** create a Render Static Site. Create a **Web Service** connected to this repository:
- Runtime: Node
- Build Command: `npm install`
- Start Command: `npm start`
- Root Directory: leave blank
- Node version: 20 or newer

The web server serves files from its own `public` directory, so the Publish Directory setting is not used. If you deploy with the Render Blueprint (`render.yaml`), it preconfigures the service as a Node Web Service.

## Environment setup
Use `.env.example` as a checklist. Set Supabase URL and **service role key only in Render environment variables**; never in frontend code or GitHub. Set a strong unique `ADMIN_PASSWORD`, `SITE_URL`, and Flutterwave test keys for testing. `FLW_SECRET_HASH` must match the webhook secret hash from Flutterwave. Start in test mode. Use USD only if the Flutterwave account is approved and configured for it.

The free support assistant uses fixed, preset responses and **does not require an OpenAI API key**.

## Before real donations
- Run `schema.sql` in Supabase SQL editor (review existing tables first to avoid duplicate/unsafe changes).
- Confirm Flutterwave has approved this specific donation/fundraising model and currency/card acceptance.
- Test hosted checkout, callback, server verification, and webhook using test credentials.
- Verify admin login and the donor records display correctly.
- Campaign stories must accurately state who receives funds and how funds will be used. Do not claim tax deductibility, nonprofit status, beneficiary verification, or affiliation unless legally established.
- Keep donor data private; add stronger session persistence, login rate limiting, anti-CSRF controls, and moderation/review before launch.

## Admin access
Visit `/admin.html`. Use the `ADMIN_PASSWORD` configured in Render. Current admin sessions are held in memory and expire when the browser cookie expires or the service restarts/deploys; re-login after restart. This package fixes cookie setting/parsing but is still a pre-launch starter and requires security hardening before production fundraising.

## Website path
The HTML/CSS/JS and assets stay in `public/`. Do not move the server, package manifest, or SQL schema into `public/`.

## Campaign photo uploads (Admin)
The Admin campaign form uses a file picker for photos instead of an image URL. Supported original formats are JPG, PNG, and WebP. The browser automatically resizes to a maximum 1600 px longest edge and compresses to 2 MB or less before upload. Photo upload requires the Supabase Storage bucket below.

### Create the bucket
In Supabase Dashboard → Storage → New bucket, create a bucket named `campaign-images` and set **Public bucket** on so public campaign pages can display photos. Do not add public upload permissions: uploads are handled by the authenticated Admin server using the Supabase service-role secret.

Campaign images are uploaded to `campaigns/` paths and their public URLs are saved to each campaign's `image_url` database field. Replacing an image uploads a new file; old files are not automatically deleted.

## Donation receipts

After Flutterwave redirects back from a successful payment, KindGivers verifies the transaction server-side and shows a receipt page with a unique receipt number, donor, campaign, date, payment reference, amount and status. The receipt can be printed or saved as PDF through the browser print dialog. Email receipt delivery is optional and requires SMTP variables on Render (`SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE`, `SMTP_USER`, `SMTP_PASS`, `RECEIPT_FROM`). Until SMTP is configured and tested, the receipt will still display on screen but email delivery is not active. Apply `receipt-columns.sql` in Supabase before using receipt generation. Configure SMTP on Render if you want the receipt email automatically sent (SMTP values are optional; on-screen receipt remains available without them).

Receipt times are currently displayed in UTC. KindGivers does not assert that donations are tax-deductible.

### Optional receipt-email SMTP setup

Set SMTP details from your email provider in Render environment variables: host, port (normally 587), secure flag (normally false for STARTTLS), SMTP username, SMTP password, and the verified sender address. Do not commit SMTP credentials to GitHub. Test in Flutterwave test mode first.
