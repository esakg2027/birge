# Offline regression tests

Run the real `index.html` in headless Chromium with the Supabase CDN bundle and all
Supabase HTTP calls replaced by local stubs, so no accounts or network are needed.

```bash
python3 -m http.server 8099 &          # from the repo root
cd tests/local && npm install && npx playwright install chromium
npm run bundle && npm test
```

Covered: calculator recovery after an error (T1), profile saving without a session (T2),
stored-XSS via reaction text (T3), tab-refocus does not reset navigation (T4),
hold-to-record on browsers that only support MP4 (T5).
`tests/birge-smoke.cjs` still checks the published site; these tests check the code in the working tree.
