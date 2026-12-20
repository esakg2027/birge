// Targeted regression probes. Usage: BASE=http://localhost:PORT/ node bugs.cjs
const { chromium } = require('playwright');
const H = require('./harness.cjs');
const BASE = process.env.BASE || 'http://localhost:8099/';
const UID = '11111111-1111-4111-8111-111111111111', PEER = '22222222-2222-4222-8222-222222222222';
const CID = '33333333-3333-4333-8333-333333333333', MID = '44444444-4444-4444-8444-444444444444';
const b64u = o => Buffer.from(JSON.stringify(o)).toString('base64url');
const jwt = 'x.' + b64u({ sub: UID, exp: Math.floor(Date.now() / 1000) + 7200, role: 'authenticated', aud: 'authenticated' }) + '.y';
const user = { id: UID, aud: 'authenticated', role: 'authenticated', email: 'me@example.com', user_metadata: { display_name: 'Me' }, app_metadata: {}, created_at: new Date().toISOString() };
const now = new Date().toISOString();
const EVIL = '" onmouseover="window.__xss=1" x="';
const results = [];
const rec = (name, ok, info) => { results.push({ name, ok, info }); console.log((ok ? 'PASS ' : 'FAIL ') + name + (info ? ' — ' + info : '')); };
let profileFetches = 0;

function mockApi(req) {
  const u = new URL(req.url()); const p = u.pathname; const accept = req.headers()['accept'] || '';
  const single = accept.includes('vnd.pgrst.object');
  const send = (rows) => ({ status: 200, contentType: 'application/json', body: JSON.stringify(single ? (rows[0] ?? null) : rows) });
  if (p.startsWith('/auth/v1/token')) return { status: 200, contentType: 'application/json', body: JSON.stringify({ access_token: jwt, token_type: 'bearer', expires_in: 7200, expires_at: Math.floor(Date.now() / 1000) + 7200, refresh_token: 'r', user }) };
  if (p.startsWith('/auth/v1/user')) return { status: 200, contentType: 'application/json', body: JSON.stringify(user) };
  if (req.method() !== 'GET' && !p.startsWith('/rest/v1/rpc')) return { status: 204, body: '' };
  if (p.startsWith('/rest/v1/rpc/')) return { status: 200, contentType: 'application/json', body: '0' };
  const q = u.searchParams;
  if (p.endsWith('/birge_private_profiles')) {
    profileFetches++;
    const who = (q.get('user_id') || '').replace('eq.', '');
    if (who === UID) return send([{ user_id: UID, username: 'me_11111', display_name: 'Me', city: '', bio: '', interests: [], age_verification_status: 'verified', e2ee_public_key: null }]);
    if (who === PEER) return send([{ user_id: PEER, username: 'peer', display_name: 'Peer', avatar_path: null, e2ee_public_key: null }]);
    return send([]);
  }
  if (p.endsWith('/birge_private_chat_members')) return send([{ chat_id: CID, user_id: UID }, { chat_id: CID, user_id: PEER }]);
  if (p.endsWith('/birge_private_chats')) return send([{ id: CID, title: 'Chat', created_at: now }]);
  if (p.endsWith('/birge_private_messages')) return send([{ id: MID, chat_id: CID, sender_id: PEER, body: 'hello', created_at: now, is_encrypted: false, encryption_version: null }]);
  if (p.endsWith('/birge_private_reactions')) return send([{ message_id: MID, user_id: PEER, reaction: EVIL, created_at: now }]);
  return send([]);
}

async function newApp(browser, opts) {
  H.state.mock = mockApi;
  const page = await H.newPage(browser, opts || { viewport: { width: 390, height: 844 } });
  page.errors = []; page.on('pageerror', e => page.errors.push(e.message));
  await page.goto(BASE, { waitUntil: 'domcontentloaded' });
  await page.locator('#keys button').first().waitFor({ timeout: 15000 });
  await page.waitForFunction(() => typeof window.birgeAuthSubmit === 'function', null, { timeout: 15000 });
  return page;
}
const press = async (page, ks) => { for (const k of ks) { const labels = await page.locator('#keys button').allTextContents(); await page.locator('#keys button').nth(labels.findIndex(v => v.trim() === k)).click(); } };
async function login(page) {
  await press(page, ['4', '+', '4', '=']);
  await page.fill('#email', 'me@example.com'); await page.fill('#password', 'secret123');
  await page.evaluate(() => window.birgeAuthSubmit());
  await page.waitForFunction(() => !document.getElementById('app').classList.contains('hide') && window.birgeAdultApproved === true, null, { timeout: 15000 });
  await page.waitForTimeout(500);
}

(async () => {
  const browser = await chromium.launch({ headless: true, args: ['--use-fake-device-for-media-stream', '--use-fake-ui-for-media-stream'] });
  try {
    // T1 calculator must recover after an error
    { const page = await newApp(browser); await press(page, ['=']); const e = (await page.locator('#display').innerText()).trim(); await press(page, ['5']); const d = (await page.locator('#display').innerText()).trim();
      rec('T1 calculator recovers after error', e === 'Ошибка' && d === '5', `after "=": "${e}", then "5": "${d}"`); await page.context().close(); }

    // T2 birgeSaveProfile without session must give friendly message, not a TypeError
    { const page = await newApp(browser); await page.evaluate(() => window.birgeSaveProfile()).catch(() => { }); await page.waitForTimeout(300);
      const st = await page.locator('#profileStatus').innerText(); const err = page.errors.join('|');
      rec('T2 saveProfile guards missing session / validates input', !err && /Сессия|войди/i.test(st), `status="${st}" errors="${err}"`); await page.context().close(); }

    // T3 stored XSS via reaction text
    { const page = await newApp(browser); await login(page);
      await page.evaluate(() => document.querySelector('#chatlist [data-open], #recent [data-open]')?.click()); await page.waitForSelector('.reaction-pill', { timeout: 10000 });
      const attrs = await page.locator('.reaction-pill').first().evaluate(el => el.getAttributeNames());
      await page.locator('.reaction-pill').first().dispatchEvent('mouseover'); const fired = await page.evaluate(() => window.__xss === 1);
      rec('T3 reaction text cannot inject attributes (XSS)', !attrs.includes('onmouseover') && !fired, `attrs=[${attrs}] handlerFired=${fired}`); await page.context().close(); }

    // T4 tab refocus (supabase re-emits SIGNED_IN) must not reset navigation / reload everything
    { profileFetches = 0; const page = await newApp(browser); await login(page);
      await page.evaluate(() => page('settings')); const before = profileFetches;
      await page.evaluate(() => document.dispatchEvent(new Event('visibilitychange'))); await page.waitForTimeout(1500);
      const sec = await page.evaluate(() => document.querySelector('.section.show')?.id);
      rec('T4 refocus keeps current section and does not re-init', sec === 'settings' && profileFetches === before, `section=${sec}, profile fetches ${before}->${profileFetches}`); await page.context().close(); }

    // T5 video recording must pick a MIME type the browser supports (Safari: mp4 only)
    { const page = await newApp(browser); await press(page, ['4', '+', '4', '=']);
      await page.evaluate(() => { class MR { static isTypeSupported(t) { return t.startsWith('video/mp4'); } constructor(s, o) { if (o && o.mimeType && !MR.isTypeSupported(o.mimeType)) throw new DOMException('unsupported', 'NotSupportedError'); this.mimeType = (o && o.mimeType) || 'video/mp4'; this.state = 'inactive'; } start() { this.state = 'recording'; } stop() { this.state = 'inactive'; this.onstop && this.onstop(); } } window.MediaRecorder = MR; });
      await page.evaluate(() => window.birgeCameraOpen('user')); await page.waitForTimeout(1200);
      const box = await page.locator('#birgeHoldRecord').boundingBox(); await page.mouse.move(box.x + 5, box.y + 5);
      await page.locator('#birgeHoldRecord').dispatchEvent('pointerdown', { pointerId: 1, bubbles: true });
      await page.waitForTimeout(300); const status = await page.locator('#birgeCameraStatus').innerText(); const toast = await page.locator('#birgeToast').count() ? await page.locator('#birgeToast').innerText() : '';
      rec('T5 hold-to-record works when only mp4 is supported', /Идёт запись/.test(status), `status="${status}" toast="${toast}"`); await page.context().close(); }
  } finally { await browser.close(); }
  const failed = results.filter(r => !r.ok).length; console.log(`\n${results.length - failed}/${results.length} passed`); process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e.stack || e); process.exit(2); });
