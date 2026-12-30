const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  const errors = [];
  page.on('console', msg => {
    if (msg.type() === 'error') errors.push(msg.text());
  });
  page.on('pageerror', err => errors.push(err.message));

  await page.goto('https://aliasfoxkde.github.io/RollerRiot-EXP/', { waitUntil: 'networkidle' });
  await page.waitForTimeout(15000);
  await page.screenshot({ path: 'shots/web_check.png' });

  if (errors.length > 0) {
    console.error('CONSOLE ERRORS:', errors);
    process.exit(1);
  }
  console.log('PASS: no console errors');
  await browser.close();
})();