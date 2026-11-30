const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { chromium, seed, semantics, reach } = require('./verify_stabilization_226_chrome.cjs');

const url = process.env.MENTI_WEB_URL || 'http://127.0.0.1:7357';
const baseline = process.env.MENTI_BASELINE_URL;
const output = process.env.MENTI_EVIDENCE_DIR;
const role = (page, kind, name) => page.getByRole(kind, { name, exact: typeof name === 'string' }).first();
const pref = name => 'flutter.mennyiment_' + name;
const encode = value => JSON.stringify(JSON.stringify(value));

// Flutter's accessibility client has the same visible touch targets as the canvas.
async function tap(page, locator) {
  await semantics(page);
  let box = (await locator.count()) ? await locator.boundingBox({timeout: 1200}) : null;
  const viewport = page.viewportSize();
  if (!box || box.y + box.height / 2 < 0 || box.y + box.height / 2 >= viewport.height) {
    await reach(page, locator);
    box = await locator.boundingBox();
  }
  assert(box);
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await page.waitForTimeout(440);
}

async function metrics(page) {
  const session = await page.context().newCDPSession(page);
  await session.send('Performance.enable');
  await session.send('HeapProfiler.collectGarbage');
  const { metrics } = await session.send('Performance.getMetrics');
  await session.detach();
  return Object.fromEntries(metrics.filter(item =>
    ['JSHeapUsedSize', 'JSHeapTotalSize', 'Nodes', 'Documents'].includes(item.name))
    .map(item => [item.name, item.value]));
}

async function capture(page, name) {
  await page.waitForLoadState('networkidle');
  await page.waitForTimeout(750);
  await page.screenshot({path: path.join(output, name + '.png')});
}

async function mediaImport(page) {
  await tap(page, role(page, 'button', /További műveletek/));
  const preview = role(page, 'menuitem', /Környezeti média előnézete/)
    .or(role(page, 'button', /Környezeti média előnézete/)).first();
  await preview.evaluate(item => item.click());
  const pending = page.waitForEvent('filechooser');
  await tap(page, role(page, 'button', 'Helyi kép kiválasztása'));
  const chooser = await pending;
  await chooser.setFiles(path.resolve('assets/life/home.webp'));
  for (let attempt = 0; attempt < 20; attempt++) {
    if (/Helyi próbakép/.test(await page.locator('body').ariaSnapshot())) break;
    await page.waitForTimeout(500);
  }
  assert.match(await page.locator('body').ariaSnapshot(), /Helyi próbakép/);
  await tap(page, role(page, 'button', 'Beépített kép visszaállítása'));
  assert.match(await page.locator('body').ariaSnapshot(), /Beépített kép/);
  await tap(page, role(page, 'button', 'Vissza'));
}

(async () => {
  fs.mkdirSync(output, { recursive: true });
  const browser = await chromium.launch({
    executablePath: process.env.CHROME_BIN,
    headless: true,
    args: ['--no-sandbox', '--disable-dev-shm-usage', '--disable-background-timer-throttling'],
  });
  const evidence = { browser: browser.version(), platform: process.platform, base: baseline, runs: [] };
  try {
    for (const [lang, family, width] of [['hu', 'boy', 420], ['en', 'girl', 390], ['hu', 'neutral', 320]]) {
      const hu = lang === 'hu';
      const key = lang + '-' + family;
      const context = await browser.newContext({
        viewport: { width, height: 860 },
        timezoneId: 'Europe/Budapest',
        reducedMotion: 'no-preference',
        ...(key === 'hu-boy' && process.env.MENTI_RECORD_VIDEO === '1'
          ? {recordVideo: {dir: output, size: {width: 420, height: 860}}} : {}),
      });
      const fixture = {
        ...seed(lang, family),
        [pref('complete_look_v1')]: encode({version: 1, active: true, look: family === 'boy' ? 'boy-festival-v1' : family + '-base-v1'}),
        [pref('reduce_motion_v1')]: 'false',
      };
      const identityKey = pref('identity_v22');
      const identity = JSON.parse(JSON.parse(fixture[identityKey]));
      identity.profile.name = 'Menti';
      fixture[identityKey] = encode(identity);
      const externalRequests = [];
      await context.route('**/*', route => {
        if (new URL(route.request().url()).origin === new URL(url).origin) return route.continue();
        externalRequests.push(route.request().url());
        return route.abort();
      });
      await context.addInitScript(values => {
        if (localStorage.getItem('universe_test_seed')) return;
        for (const [name, value] of Object.entries(values)) localStorage.setItem(name, value);
        localStorage.setItem('universe_test_seed', '1');
      }, fixture);
      const page = await context.newPage();
      page.setDefaultTimeout(25000);
      const errors = [];
      page.on('pageerror', e => errors.push(e.message));
      await page.addInitScript(() => {
        window.mentiClips = [];
        document.addEventListener('timeupdate', event => {
          const v = event.target;
          if (v instanceof HTMLVideoElement && v.currentTime > .12) {
            window.mentiClips.push({src: v.currentSrc, time: v.currentTime});
          }
        }, true);
      });
      const start = Date.now();
      await page.goto(url, {waitUntil: 'networkidle'});
      // Semantics activation can select the system reduced-motion path.
      await page.waitForFunction(() => window.mentiClips.length > 0 ||
        [...document.querySelectorAll('video')].some(video => video.currentTime > .12),
      null, { timeout: 20000 });
      const initialMotion = await page.evaluate(() => [...document.querySelectorAll('video')]
        .filter(video => video.currentTime > .12)
        .map(video => ({src: video.currentSrc, time: video.currentTime})));
      await semantics(page);
      const pet = role(page, 'button', hu ? /Menti megszólítása/ : /Talk to Menti/);
      await pet.waitFor({state: 'visible'});
      const homeReadyMs = Date.now() - start;
      // Let the welcome clip return to the unchanged portrait.
      await page.waitForTimeout(4100);
      await capture(page, key + '-otthon');
      const current = await metrics(page);
      await tap(page, pet);
      await page.waitForTimeout(1800);
      const clips = [...initialMotion, ...await page.evaluate(() => window.mentiClips)];
      if (key === 'hu-boy') await mediaImport(page);
      await tap(page, role(page, 'button', hu ? 'Beszélgetés a kanapén' : 'Chat on the sofa'));
      const gameIdea = role(page, 'button', hu ? 'Játékötlet' : 'Game idea');
      try {
        await tap(page, gameIdea);
      } catch (error) {
        await page.screenshot({path: path.join(output, key + '-chat-error.png')});
        throw new Error(await page.locator('body').ariaSnapshot(), {cause: error});
      }
      await capture(page, key + '-beszelgetes');
      await tap(page, role(page, 'button', hu ? 'Vissza' : 'Back'));
      await tap(page, role(page, 'tab', hu ? 'Világ' : 'World'));
      await capture(page, key + '-terkep');
      const forest = role(page, 'button', hu ? /Kalanderdő/ : /Adventure Woods/);
      await tap(page, forest);
      await capture(page, key + '-kaland');
      await tap(page, role(page, 'button', hu ? 'Vissza' : 'Back'));
      const observatory = role(page, 'button', hu ? /Csillagpark/ : /Starlight Park/);
      await tap(page, observatory);
      await capture(page, key + '-csillagpark');
      await tap(page, role(page, 'button', hu ? 'Vissza' : 'Back'));
      await tap(page, role(page, 'button', hu ? /Menti Pénzügy/ : /Menti Finance/));
      await capture(page, key + '-penzugy');
      assert.match(await page.locator('body').ariaSnapshot(), hu ? /Ismert költés/ : /Known spending/);
      await tap(page, role(page, 'button', hu ? 'Vissza' : 'Back'));
      await tap(page, role(page, 'tab', hu ? 'Játék' : 'Play'));
      await tap(page, role(page, 'button', hu ? /Csillagfutam/ : /Star Run/));
      const build = await (await page.request.get(url + '/build-info.txt')).text();
      await context.setOffline(true);
      await tap(page, role(page, 'button', hu ? 'Indulás' : 'Start'));
      for (let move = 0; move < 8; move++) {
        await page.keyboard.press(move % 2 === 0 ? 'ArrowLeft' : 'ArrowRight');
        await page.waitForTimeout(450);
      }
      await capture(page, key + '-jatek');
      await role(page, 'button', hu ? 'Új menet' : 'Play again').waitFor({state: 'visible',timeout: 45000});
      const saved = await page.evaluate(key => localStorage.getItem(key), pref('drinks_v1'));
      assert.equal(saved, fixture[pref('drinks_v1')]);
      assert.deepEqual(errors, []);
      const recording = page.video() && await page.video().path();
      await context.close();
      if (recording) fs.renameSync(recording, path.join(output, 'MennyiMent-4.1-bemutato.webm'));
      evidence.runs.push({ lang, family, width, homeReadyMs, memory: current, offlineRun: true, journalPreserved: true,
        build,
        externalRequests, clips: [...new Set(clips.map(clip => clip.src.split('/').at(-1)))] });
      if (baseline) {
        const before = await browser.newContext({
          viewport: {width, height: 860},
          timezoneId: 'Europe/Budapest',
        });
        await before.addInitScript(values => {
          for (const [name, value] of Object.entries(values)) localStorage.setItem(name, value);
        }, fixture);
        const old = await before.newPage();
        const beforeStart = Date.now();
        await old.goto(baseline, {waitUntil: 'networkidle'});
        await semantics(old);
        const beforeReadyMs = Date.now() - beforeStart;
        await old.waitForTimeout(4100);
        await old.screenshot({path: path.join(output, key + '-elotte.png')});
        evidence.runs.at(-1).baseline = { homeReadyMs: beforeReadyMs, memory: await metrics(old) };
        await before.close();
      }
      fs.writeFileSync(path.join(output, 'chrome-evidence.json'), JSON.stringify(evidence, null, 2));
    }
  } finally {
    await browser.close();
  }
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
