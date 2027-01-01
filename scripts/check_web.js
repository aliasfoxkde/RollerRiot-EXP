#!/usr/bin/env node
/**
 * Web deployment check for Roller Riot.
 *
 * Usage:
 *   node scripts/check_web.js [url]
 *
 * If no URL is provided, defaults to the GitHub Pages deployment.
 *
 * Examples:
 *   node scripts/check_web.js
 *   node scripts/check_web.js https://aliasfoxkde.github.io/RollerRiot-EXP/
 *   node scripts/check_web.js http://localhost:8000
 *
 * Exit codes:
 *   0  No console errors detected
 *   1  Console errors found or page failed to load
 */

const { chromium } = require('playwright');

const DEFAULT_URL = 'https://aliasfoxkde.github.io/RollerRiot-EXP/';

(async () => {
  const args = process.argv.slice(2);
  if (args.includes('--help') || args.includes('-h') || args.includes('help')) {
    console.log(`Web deployment check for Roller Riot.

Usage:
  node scripts/check_web.js [url]

If no URL is provided, defaults to the GitHub Pages deployment.

Examples:
  node scripts/check_web.js
  node scripts/check_web.js https://aliasfoxkde.github.io/RollerRiot-EXP/
  node scripts/check_web.js http://localhost:8000

Exit codes:
  0  No console errors detected
  1  Console errors found or page failed to load`);
    process.exit(0);
  }

  const url = args[0] || DEFAULT_URL;
  console.log(`Checking web deployment: ${url}`);

  const browser = await chromium.launch();
  const page = await browser.newPage();
  const errors = [];
  
  page.on('console', msg => {
    if (msg.type() === 'error') errors.push(msg.text());
  });
  page.on('pageerror', err => errors.push(err.message));

  try {
    await page.goto(url, { waitUntil: 'networkidle', timeout: 30000 });
    await page.waitForTimeout(15000);
    await page.screenshot({ path: 'shots/web_check.png' });

    if (errors.length > 0) {
      console.error('CONSOLE ERRORS:');
      errors.forEach(err => console.error('  -', err));
      process.exit(1);
    }
    
    console.log('PASS: no console errors');
    console.log(`Screenshot saved: shots/web_check.png`);
  } catch (err) {
    console.error('FAILED to load page:', err.message);
    console.error(`Example: Check that the URL is accessible: ${url}`);
    process.exit(1);
  } finally {
    await browser.close();
  }
})();