# BIRGE Private

BIRGE Private is a responsive, installable web app hosted on Render and backed by Supabase.

- Live site: https://birge-private.onrender.com
- Source branch: `private-chat`
- Supabase project: `foaskcavbqxjbabrslgd`
- Render service: `birge-private`

## Current implementation

- Email/password and Google OAuth UI (Google provider must be enabled in Supabase Auth).
- Private Supabase Storage bucket and row-level access policies.
- Browser-side ECDH P-256 + HKDF + AES-GCM encryption for new text messages and uploaded attachments.
- Device private key stored in IndexedDB; the current key model is device-bound and does not yet provide multi-device key sync, key recovery, authenticated safety-number verification, or the Signal Double Ratchet. Do not advertise this version as independently audited secure messaging.
- Sumsub age-verification Edge Function and WebSDK UI. It remains inactive until the Sumsub secrets and webhook are configured.
- Original in-app sticker cards, voice/video recording, front/back camera capture, map modal for Google Satellite and 2GIS.
- PWA installability and app-switch privacy blur. Browser screenshot prevention is not possible.

## Required production configuration

### Supabase Edge Function secrets

In Supabase Dashboard → Edge Functions → Secrets, set:

- `SUMSUB_APP_TOKEN`
- `SUMSUB_SECRET_KEY`
- `SUMSUB_LEVEL_NAME`
- `SUMSUB_WEBHOOK_SECRET`

Use a Sumsub Sandbox app token/secret first. Create an age-check level requiring an 18+ outcome. Then configure a Sumsub webhook to:

`https://foaskcavbqxjbabrslgd.supabase.co/functions/v1/birge-age-verification`

Enable the `applicantReviewed` event and HMAC SHA-256 signature. The webhook secret must match `SUMSUB_WEBHOOK_SECRET`. Production access requires Sumsub approval and production credentials.

### Maps

The map modal accepts Google Maps JavaScript API and 2GIS MapGL keys. Restrict both keys to the BIRGE domain before using them. Google Maps Platform may require billing; 2GIS provides a demo key for evaluation and paid usage plans.

### Auth

Enable Google as an Auth provider in Supabase and configure the provider redirect URI:

`https://foaskcavbqxjbabrslgd.supabase.co/auth/v1/callback`

Enable leaked-password protection in Supabase Auth settings.

## Security limitations to close before broad launch

- Integrate an audited Signal-protocol implementation with multi-device sessions, recovery, device verification and forward secrecy.
- Build native Android/iOS wrappers for platform-specific screen-capture deterrence. Web browsers cannot reliably block screenshots or external camera capture.
- Complete a Sumsub Sandbox verification and webhook round-trip, then move to production.
- Configure shared, domain-restricted Google and 2GIS keys for all users.
- Run browser/device integration tests, accessibility checks, penetration testing and a privacy/legal review.
