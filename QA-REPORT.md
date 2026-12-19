# BIRGE production verification report

Date: 2026-12-20  
Target: https://birge-private.onrender.com/  
Repository branch: `private-chat`  
Supabase project: `foaskcavbqxjbabrslgd`

## Automated browser checks

The GitHub Actions workflow `.github/workflows/birge-smoke.yml` runs Playwright against the published Render URL. The expanded smoke test covers:

- HTTP response and calculator keypad structure.
- Normal calculator arithmetic (`2 + 3 = 5`).
- Private calculator gate (`4 + 4 = 8`).
- Login / registration UI switching and the 18+ attestation control.
- Mobile, tablet, and desktop horizontal overflow checks (390 / 768 / 1440 CSS px).
- Presence of the main application sections and expected client handlers.
- Presence of the E2EE safety warning.
- Uncaught page exceptions.

The smoke test does **not** authenticate as a real user and does not claim to validate cross-account messaging.

## Supabase checks

Read-only checks confirmed:

- Project status: `ACTIVE_HEALTHY`.
- All 29 public tables have RLS enabled.
- Storage bucket `birge-private` is private (`public = false`).
- Age-verification Edge Function `birge-age-verification` is deployed and ACTIVE.
- Security advisor returned no critical findings in the queried category.

Current data-level verification found two profiles, both unverified; one legacy or non-v2 message row; zero messages satisfying the current v2 encrypted-message policy; zero profile-media rows; and zero registered devices. No user message contents or email addresses were included in this report.

## Production blockers — do not represent as complete

- Google OAuth provider configuration and an actual Google sign-in were not verified.
- No authorized test accounts were provisioned, so registration confirmation, sign-in, profile writes, media uploads, discovery actions, chat creation, realtime delivery/read receipts, and cross-device flows were not end-to-end tested.
- The browser currently creates a static ECDH P-256 key and derives a chat key with HKDF/AES-GCM. This is not Signal PQXDH + Double Ratchet, has no verified key fingerprint flow, and has not had an independent cryptographic audit.
- Message and attachment sending remain deliberately disabled in the client. This is consistent with the database policy requiring encrypted v2 payloads and avoids exposing users to an unverified encryption scheme.
- Camera access and recording need a real-device permission test; automated headless checks only verify that the controls and handlers are present.
- Age verification requires valid Sumsub credentials/configuration and a completed provider review. An 18+ checkbox is not identity or age verification.

## Security and performance follow-up

Supabase advisors also reported a warning for leaked-password protection being disabled, several RLS initialization-plan performance findings, and four callable SECURITY DEFINER functions. These should be reviewed before broad public launch. The critical-severity security query returned no findings, which is not equivalent to an independent security audit.

## Scope protection

Only the BIRGE `private-chat` branch and BIRGE Render static site are in scope. Do not modify `calc-vault-chat` or `kalkulyator-pro`.
