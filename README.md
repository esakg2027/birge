# BIRGE Private

Responsive BIRGE dating and private-chat web app.

- Live site: https://birge-private.onrender.com
- Source: https://github.com/esakg2027/birge/tree/private-chat
- Supabase project: foaskcavbqxjbabrslgd

## Security status — do not represent as audited E2EE

The current app does **not** yet implement the Signal Protocol end-to-end. The previous static ECDH/P-256 + HKDF + AES-GCM chat key is not a Double Ratchet, does not provide forward secrecy or post-compromise security, and must not be described as Signal-grade security. The previous message-send path also inserted plaintext.

To fail closed, the current web UI blocks new message and attachment sends and the Supabase RLS policy rejects new messages unless they use the future versioned Signal ciphertext envelope `BIRGE2:` with `is_encrypted=true` and `encryption_version=2`. File attachment inserts and storage uploads are disabled pending the reviewed protocol client. Existing old messages are not retroactively encrypted; treat them as plaintext legacy data.

## Signal device infrastructure

The database now has:
- Per-device identity key and registration ID records.
- Signed prekey, Kyber/ML-KEM prekey, and one-time prekey tables.
- Authenticated, age-gated, block-aware public device directory and prekey-claim RPCs, with SECURITY DEFINER implementations hidden in the non-exposed `private` schema.
- Atomic one-time prekey consumption.
- Ciphertext-only backup envelope storage with Argon2id metadata.
- Short-lived encrypted device-link request storage.
- RLS and no anonymous access for these tables.

This is protocol infrastructure only. It does not create or process Signal sessions by itself.

## Why Signal is not marked complete

Signal's official `@signalapp/libsignal-client` NPM package is a native Node package (not a browser WASM drop-in). Signal documents its protocol libraries as unsupported for external use and subject to API changes. A third-party browser WASM adapter located during research explicitly says it is AI-generated and experimental pending review, audit, and validation. It is not safe to silently ship that as production cryptography.

A production implementation still requires:
1. A maintained, reviewed browser-compatible build of libsignal or an approved native Android/iOS client using official libsignal bindings.
2. PQXDH/ML-KEM prekey bundle processing and Double Ratchet session state.
3. Per-device session stores, replay/out-of-order handling, transactional persistence, and encrypted media envelopes.
4. Safety-number/fingerprint verification and identity-change warnings. Trust confirmations should be local and cryptographically bound to the identity key.
5. Encrypted backup and device transfer, with recovery secrets never sent to Supabase.
6. Browser/device integration tests, interoperability vectors, security review, and an independent cryptographic audit.

## Recovery and multi-device design

The database stores only opaque encrypted backup/link payloads. The client must encrypt the serialized protocol snapshot with an Argon2id-derived key before upload. The server never receives the recovery phrase or plaintext snapshot. Device linking must use ephemeral authenticated key agreement and explicit approval on the target device.

## Required external configuration

- Sumsub: configure `SUMSUB_APP_TOKEN`, `SUMSUB_SECRET_KEY`, `SUMSUB_LEVEL_NAME`, and `SUMSUB_WEBHOOK_SECRET` in Supabase Edge Function secrets, then verify the signed webhook round-trip.
- Google Maps and 2GIS: provide restricted browser API keys and configure billing/quotas.
- Supabase Auth: enable Google OAuth and leaked-password protection.

## Explicit limitations

- Web browsers cannot reliably prevent screenshots or external camera capture.
- No independent security audit has been performed.
- Do not use BIRGE for high-risk or sensitive communications until the Signal client is integrated, tested, and audited.


## Delivery and read receipts

The database now creates one receipt row per recipient when a message is inserted. Recipients advance their own receipt through the authenticated `birge_mark_chat_delivered` RPC. The sender can read receipt timestamps for their own messages; other users cannot enumerate receipts. The authenticated client can invoke the guarded helper only through its public RPC wrapper; the implementation remains in the non-exposed private schema. The receipt table is included in Supabase Realtime.

The UI renders:
- Animated clock while no server receipt exists.
- Single check for sent, not yet delivered.
- Two muted checks after delivery.
- Two green checks after the recipient opens the chat and the server records it as read.

For group conversations, the sender sees the aggregate state only when every recipient has reached that state.

## Camera capture status

The responsive camera modal supports browser camera permission, front/rear camera selection, still-photo capture, and press-and-hold video recording with local preview. Capture data remains in browser memory and is not uploaded or persisted by this UI. Media sending remains blocked until the reviewed Signal encryption client can encrypt attachment bytes and metadata end-to-end. Browser camera availability requires HTTPS and user permission.
