const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));

  const clickKey = async label => {
    const labels = await page.locator('#keys button').allTextContents();
    const index = labels.findIndex(value => value.trim() === label);
    if (index < 0) throw new Error('Calculator key missing: ' + label);
    await page.locator('#keys button').nth(index).click();
  };

  try {
    const response = await page.goto(process.env.BIRGE_URL || 'https://birge-private.onrender.com/', { waitUntil: 'domcontentloaded', timeout: 60000 });
    if (!response || response.status() >= 400) throw new Error('Live page did not return a successful HTTP response.');
    await page.locator('#keys button').first().waitFor({ state: 'visible', timeout: 20000 });
    const keys = await page.locator('#keys button').allTextContents();
    if (keys.length !== 20) throw new Error('Calculator keypad should contain 20 keys; found ' + keys.length + '.');

    const layouts = [];
    for (const width of [390, 768, 1440]) {
      await page.setViewportSize({ width, height: 900 });
      const dimensions = await page.evaluate(() => ({ viewport: window.innerWidth, document: document.documentElement.scrollWidth }));
      if (dimensions.document > dimensions.viewport + 1) throw new Error('Horizontal overflow at ' + width + 'px: ' + JSON.stringify(dimensions));
      layouts.push(dimensions);
    }

    // Ordinary calculator arithmetic must work without opening the private app.
    await page.setViewportSize({ width: 390, height: 844 });
    await clickKey('2'); await clickKey('+'); await clickKey('3'); await clickKey('=');
    let result = (await page.locator('#display').innerText()).trim();
    if (result !== '5') throw new Error('Calculator 2 + 3 should equal 5; got ' + result + '.');
    await clickKey('AC');

    // The private gate must open only after the exact 4 + 4 = 8 sequence.
    for (const key of ['4', '+', '4', '=']) await clickKey(key);
    result = (await page.locator('#display').innerText()).trim();
    if (result !== '8') throw new Error('Calculator 4 + 4 should equal 8; got ' + result + '.');
    if (!(await page.locator('#gate').evaluate(el => el.classList.contains('hide')))) throw new Error('Secret gate did not open after 4 + 4 = 8.');
    if (!(await page.locator('#auth').isVisible())) throw new Error('Authentication screen did not open after calculator gate.');


    // Newly repaired controls: theme state, visible feedback, safe send gating, map fallback, camera modal.
    await page.evaluate(() => window.setTheme?.('love'));
    if (!(await page.locator('body').evaluate(el => el.classList.contains('theme-love')))) throw new Error('Love theme did not activate.');
    await page.evaluate(() => window.setTheme?.('dark'));
    const safeComposer = await page.evaluate(() => ({
      sendDisabled: document.querySelector('.composer .btn[aria-label="Отправить"]')?.disabled ?? false,
      attachmentDisabled: document.querySelector('#file')?.disabled ?? false,
      draftPlaceholder: document.querySelector('#message')?.placeholder || ''
    }));
    if (!safeComposer.sendDisabled || !safeComposer.attachmentDisabled || !safeComposer.draftPlaceholder.includes('Signal')) {
      throw new Error('Unsafe message/attachment controls are not clearly gated: ' + JSON.stringify(safeComposer));
    }
    await page.evaluate(() => window.birgeSend?.());
    if (!(await page.locator('#birgeToast').isVisible())) throw new Error('User feedback toast did not appear.');
    await page.evaluate(() => window.birgeOpenMap?.());
    await page.locator('#birgeMapModal iframe[title="Карта местоположения"]').waitFor({ state: 'visible', timeout: 12000 });
    if (!(await page.locator('#birgeMapModal a').filter({ hasText: 'Google Satellite' }).count())) throw new Error('Google Satellite map link missing.');
    if (!(await page.locator('#birgeMapModal a').filter({ hasText: 'Открыть в 2GIS' }).count())) throw new Error('2GIS map link missing.');
    await page.locator('#birgeMapModal [data-map-close]').click();
    await page.evaluate(() => window.birgeCameraOpen?.('environment'));
    if (!(await page.locator('#birgeCameraModal').isVisible())) throw new Error('Camera modal did not open.');
    await page.evaluate(() => window.birgeCameraClose?.());

    await page.waitForFunction(() => typeof window.birgeAuthSubmit === 'function' && typeof window.googleAuth === 'function', null, { timeout: 30000 });
    const hiddenAppSections = ['#home', '#discover', '#chats', '#profile', '#settings', '#birgeCameraModal'];
    for (const selector of hiddenAppSections) {
      if (!(await page.locator(selector).count())) throw new Error('App section missing from document: ' + selector);
    }

    await page.locator('#signupTab').click();
    if (!(await page.locator('#name').isVisible())) throw new Error('Registration name field did not appear.');
    if (!(await page.locator('#adult').isVisible())) throw new Error('18+ confirmation did not appear on registration.');
    await page.locator('#loginTab').click();
    if (await page.locator('#name').isVisible()) throw new Error('Registration name field remained visible on login.');
    if (await page.locator('#adult').isVisible()) throw new Error('18+ confirmation remained visible on login.');

    // Navigation must remain available even while the account is awaiting age verification.
    await page.evaluate(() => {
      window.birgeAdultApproved = false;
      for (const id of ['home', 'discover', 'chats', 'profile', 'settings']) {
        page(id);
        if (!document.getElementById(id).classList.contains('show')) throw new Error('Navigation blocked for ' + id);
      }
    });
    if (!(await page.locator('#settings').evaluate(el => el.classList.contains('show')))) throw new Error('Settings section is not reachable.');
    await page.evaluate(() => page('profile'));

    const requiredGlobals = [
      'birgeSaveProfile', 'birgeLogout', 'birgeSwipe', 'birgeCameraOpen',
      'birgeCameraFlip', 'birgeCameraPhotoTake', 'birgeRecord',
      'birgeProfileMediaUpload', 'birgeAvatarUpload', 'birgeStartAgeVerification',
      'birgeRefreshAgeStatus', 'birgeShareProfile', 'birgeChatBackground',
      'birgeOpenMap', 'birgeSend', 'birgeUpload'
    ];
    const missing = await page.evaluate(names => names.filter(name => typeof window[name] !== 'function'), requiredGlobals);
    if (missing.length) throw new Error('Expected app handlers are missing: ' + missing.join(', '));

    // Messaging and attachments must remain disabled until the audited Signal protocol is deployed.
    const safety = await page.locator('#birgeCryptoWarning').count();
    if (safety !== 1) throw new Error('The E2EE safety warning is missing.');
    if (pageErrors.length) throw new Error('Uncaught browser exceptions: ' + pageErrors.join(' | '));

    console.log(JSON.stringify({
      status: 'PASS',
      httpStatus: response.status(),
      calculator: '2+3=5 and 4+4=8',
      privateGate: 'exact code opens auth',
      authUi: 'login/signup and 18+ controls',
      responsiveLayouts: layouts,
      appHandlersPresent: requiredGlobals.length,
      e2eeSafetyWarning: 'visible in app markup',
      pageErrors: pageErrors.length
    }, null, 2));
  } finally {
    await browser.close();
  }
})().catch(error => {
  console.error(error.stack || error.message);
  process.exit(1);
});
