const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));

  try {
    const response = await page.goto(process.env.BIRGE_URL || 'https://birge-private.onrender.com/', { waitUntil: 'domcontentloaded', timeout: 60000 });
    if (!response || response.status() >= 400) throw new Error('Live page did not return a successful HTTP response.');
    await page.locator('#keys button').first().waitFor({ state: 'visible', timeout: 20000 });
    const keys = await page.locator('#keys button').allTextContents();
    if (keys.length !== 20) throw new Error('Calculator keypad should contain 20 keys; found ' + keys.length + '.');

    for (const key of ['4', '+', '4', '=']) {
      const labels = await page.locator('#keys button').allTextContents();
      const index = labels.findIndex(label => label.trim() === key);
      if (index < 0) throw new Error('Calculator key missing: ' + key);
      await page.locator('#keys button').nth(index).click();
    }
    const result = (await page.locator('#display').innerText()).trim();
    if (result !== '8') throw new Error('Calculator 4 + 4 should equal 8; got ' + result + '.');
    if (!(await page.locator('#gate').evaluate(el => el.classList.contains('hide')))) throw new Error('Secret gate did not open after 4 + 4 = 8.');
    if (!(await page.locator('#auth').isVisible())) throw new Error('Authentication screen did not open after calculator gate.');

    await page.waitForFunction(() => typeof window.birgeAuthSubmit === 'function' && typeof window.googleAuth === 'function', null, { timeout: 30000 });
    await page.locator('#signupTab').click();
    if (!(await page.locator('#name').isVisible())) throw new Error('Registration name field did not appear.');
    if (!(await page.locator('#adult').isVisible())) throw new Error('18+ confirmation did not appear on registration.');
    await page.locator('#loginTab').click();
    if (await page.locator('#name').isVisible()) throw new Error('Registration name field remained visible on login.');
    if (await page.locator('#adult').isVisible()) throw new Error('18+ confirmation remained visible on login.');

    const width = await page.evaluate(() => ({ viewport: window.innerWidth, document: document.documentElement.scrollWidth }));
    if (width.document > width.viewport + 1) throw new Error('Mobile horizontal overflow: ' + JSON.stringify(width));

    const requiredGlobals = ['birgeSaveProfile', 'birgeLogout', 'birgeSwipe', 'birgeCameraOpen', 'birgeCameraFlip', 'birgeCameraPhotoTake', 'birgeRecord', 'birgeProfileMediaUpload', 'birgeAvatarUpload'];
    const missing = await page.evaluate(names => names.filter(name => typeof window[name] !== 'function'), requiredGlobals);
    if (missing.length) throw new Error('Expected app handlers are missing: ' + missing.join(', '));
    if (pageErrors.length) throw new Error('Uncaught browser exceptions: ' + pageErrors.join(' | '));

    console.log(JSON.stringify({ status: 'PASS', httpStatus: response.status(), calculator: '4+4=8 and gate opens', auth: 'login/signup toggle', mobileViewport: width, appHandlersPresent: requiredGlobals.length, pageErrors: pageErrors.length }, null, 2));
  } finally {
    await browser.close();
  }
})().catch(error => {
  console.error(error.stack || error.message);
  process.exit(1);
});