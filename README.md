# KindGivers — Donation website starter

KindGivers is a one-admin donation-story website. Visitors do not create accounts. They can browse published campaigns, open a campaign's own URL, share it, enter their name/email/amount, and continue to Flutterwave's hosted checkout.


## Included
- Responsive public landing page, story cards, search and category chips
- Campaign-specific URLs (`/?story=campaign-slug`), share button (native share or copy link)
- Donation form (name, email, amount, optional anonymous display)
- Flutterwave hosted checkout creation server-side
- Server-side transaction verification on return + webhook verification
- Admin sign-in, create/edit/publish/unpublish/feature/delete campaigns
- Admin donations table with status
- Supabase SQL schema


## Important before publishing
**Use only genuine, accurately described fundraisers.** Clearly disclose who receives funds, how funds will be used, and whether the campaign organizer is the beneficiary or is collecting for someone else. Do not imply US registration, tax-deductible status, verified beneficiary status, or a nonprofit affiliation unless true and legally supported.

Flutterwave may require prior approval for crowdfunding or international-card acceptance. Confirm that your account and this specific donation model are approved before accepting live money. USD checkout also depends on your account/payment configuration and eligibility.


## Setup
1. Create a Supabase project and open SQL Editor.
2. Run `schema.sql`.
3. Create a Render Web Service from this folder/repository; Build command `npm install`, Start command `npm start`, Node 20+.
4. Add Render environment variables from `.env.example` (never paste your live secret keys into chat or frontend code).
5. Use a strong unique `ADMIN_PASSWORD`; keep the Flutterwave secret key and Supabase service-role key private.
6. Set `SITE_URL` to the deployed site origin.
7. For live AI chat support, add `OPENAI_API_KEY` to Render and optionally set `OPENAI_MODEL` (default: `gpt-4o-mini`). Keep the key private. Without it, the chatbot will tell visitors to use the support form.
8. Set Flutterwave to Test mode first. Configure webhook URL: `https://YOUR-SITE/api/flutterwave-webhook` and a matching webhook secret hash in Render `FLW_SECRET_HASH`.
9. Verify test payments, payment callback, donation status and campaign progress. Switch to live only when Flutterwave approves your account and campaign model.


## Render notes
- This app is stateless except the in-memory admin session set. A deploy/restart logs the admin out; sign in again.
- Campaigns and donations persist in Supabase.
- Campaign image URLs are used in this starter; no image-upload service is configured yet.
- For production, add a robust session store, rate limits, spam controls, stricter admin authentication, privacy policy, terms, contact details, and campaign review workflow.


## Payment flow
The browser sends the selected campaign, donor name, donor email, and amount to `/api/donate`. The server stores a pending donation and creates a Flutterwave hosted checkout. Payment is marked successful only after a server-side transaction verification checks status, reference, amount, and currency. The webhook checks `verif-hash`, then verifies the transaction with Flutterwave API. Do not trust client-side success messages or redirects alone.


## Sample content
No sample donation campaigns are included. Publish real stories with truthful descriptions and appropriate permission for photographs before taking donations.

## Contact page and support assistant

A dedicated `/contact.html` page is included with a guided automated support assistant for donation steps, campaign browsing, payment guidance, anonymous donations, and tax questions. The assistant can use a live AI model when `OPENAI_API_KEY` is configured. It receives a short list of published campaign details for context, but it cannot access or verify payment records. Public chat requests are rate-limited and capped in length. Visitors can escalate via the support form; messages are stored in the Supabase `support_requests` table and appear in the private Admin dashboard's Support inbox.


**Database update:** Re-run the complete `schema.sql` in Supabase SQL Editor to create the `support_requests` table along with the campaigns and donations tables. Keep the Supabase service-role key server-only.
