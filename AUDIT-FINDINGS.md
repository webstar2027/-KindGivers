# KindGivers Audit Findings (from uploaded ZIP + deployment screenshot)

## Critical visual issue
- `public/styles.css` contained malformed CSS around `.trust-strip`: a missing closing brace caused selectors to merge.
- The final mobile media query was left open, so `.story-full` and `.brand-logo` rules were effectively trapped in the mobile query.
- The logo size rule was consequently not applied on desktop. The logo PNG's intrinsic dimensions could be rendered huge and overlap the hero title, matching the uploaded screenshot.
- Responsive rules were nested/unclosed; tablet/mobile breakpoints needed a clean rewrite.

## Deployment architecture issue
- The archive is a Node/Express backend (`server.js`, `package.json`, Supabase/payment endpoints), not a static-only site.
- Render must deploy it as a **Web Service**, with `npm install` and `npm start`; do not use Static Site / Publish Directory `public`.
- Static asset serving was relative to the process working directory. It now uses `path.join(__dirname, 'public')`.

## Backend defects corrected in this revision
- Admin login/logout used `res.cookie()` and `res.clearCookie()` without cookie-parser (Express does not supply those helpers). Cookie set/clear now uses explicit `Set-Cookie` headers and the existing parser.
- Support chat is changed to local preset answers so it no longer requires an OpenAI API key or sends user chat to an external AI provider.
- Added a donor-email column to the SQL schema with an additive `ALTER TABLE ... ADD COLUMN IF NOT EXISTS` for existing databases; server saves donor email in pending donation record.

## Still not production-ready
- Admin session tokens are held in memory, so restarts invalidate sessions; needs a persistent session store and expiry.
- Admin login has no rate limiting; CSRF protection and more secure auth should be added.
- The server must be tested against real Supabase and Flutterwave test-mode credentials before launch.
- Crowdfunding/payment model and USD acceptance must be explicitly approved by Flutterwave.
- Do not accept real payments until the entire payment callback/webhook and server-side verification flow is tested.

## File organization
- Public browser files and assets belong under `public/`.
- Server code, package manifest, environment template, SQL schema, Render Blueprint, and README belong at project root—not inside `public/`.
