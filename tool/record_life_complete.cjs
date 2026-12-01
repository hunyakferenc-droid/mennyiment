const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { spawnSync } = require('node:child_process');
const { chromium, seed, semantics, reach } = require('./verify_stabilization_226_chrome.cjs');

const url = process.env.MENTI_WEB_URL || 'http://127.0.0.1:7357';
const baseline = process.env.MENTI_BASELINE_URL;
const out = process.env.MENTI_EVIDENCE_DIR;
const pref = name => 'flutter.mennyiment_' + name;
const encode = value => JSON.stringify(JSON.stringify(value));

function control(page, name) {
  return ['button', 'checkbox', 'switch', 'tab', 'textbox']
    .map(role => page.getByRole(role, { name, exact: typeof name === 'string' }))
    .reduce((combined, next) => combined.or(next)).first();
}

async function tap(page, name) {
  await semantics(page);
  const target = control(page, name);
  if (name === 'Vissza') {
    await target.waitFor({state: 'visible'});
    await target.evaluate(button => button.click());
    await page.waitForTimeout(500);
    return;
  }
  let box = (await target.count()) ? await target.boundingBox({timeout: 1200}) : null;
  if (!box || box.y + box.height / 2 < 0 || box.y + box.height / 2 >= page.viewportSize().height) {
    await reach(page, target);
    box = await target.boundingBox();
  }
  assert(box);
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await page.waitForTimeout(420);
}

async function openRoute(page, name, title) {
  await semantics(page);
  const target = control(page, name);
  if (!await target.count()) await reach(page, target);
  await target.waitFor({state: 'visible'});
  await target.evaluate(element => element.click());
  if (title) {
    await page.getByRole('heading', {name: title, exact: true}).waitFor();
  }
  await page.waitForTimeout(500);
}

async function see(page, name) {
  await control(page, name).waitFor({state: 'visible', timeout: 15000});
}

async function shot(page, name) {
  await page.waitForTimeout(1050);
  await page.screenshot({path: path.join(out, 'complete-' + name + '.png')});
}

async function type(page, label, value) {
  await tap(page, label);
  await page.keyboard.press('Control+a');
  await page.keyboard.type(value);
  await page.keyboard.press('Tab');
}

async function captureAudio(page) {
  await page.addInitScript(() => {
    const linked = new WeakSet();
    const mediaPlayed = new Set();
    const play = HTMLMediaElement.prototype.play;
    let ctx, bus, recorder;
    window.completeAudio = {
      async start() {
        ctx = new AudioContext();
        await ctx.resume();
        bus = ctx.createMediaStreamDestination();
        recorder = new MediaRecorder(bus.stream, {mimeType: 'audio/webm;codecs=opus'});
        const chunks = [];
        recorder.addEventListener('dataavailable', event => chunks.push(event.data));
        window.completeAudio.stop = () => new Promise(resolve => {
          recorder.addEventListener('stop', () => {
            const reader = new FileReader();
            reader.onload = () => resolve({
              bytes: reader.result.split(',')[1],
              sounds: [...mediaPlayed],
            });
            reader.readAsDataURL(new Blob(chunks, {type: 'audio/webm'}));
          }, { once: true });
          recorder.stop();
        });
        recorder.start();
      },
    };
    HTMLMediaElement.prototype.play = function (...args) {
      const asset = this.currentSrc || this.src;
      if (ctx && asset.includes('/assets/life_complete/audio/') && !linked.has(this)) {
        const source = ctx.createMediaElementSource(this);
        source.connect(bus);
        source.connect(ctx.destination);
        linked.add(this);
        this.addEventListener('timeupdate', () => {
          if (this.currentTime > 0.03) mediaPlayed.add(asset.split('/').at(-1));
        });
      }
      return play.apply(this, args);
    };
  });
}

async function runRace(page) {
  await page.evaluate(() => {
    const samples = [];
    let running = true;
    function frame(time) {
      samples.push(time);
      if (running) requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
    window.finishRaceTiming = () => {
      running = false;
      const intervals = samples.slice(1).map((stamp, i) => stamp - samples[i]);
      intervals.sort((a, b) => a - b);
      const elapsed = samples.at(-1) - samples[0];
      const percentile = value => intervals[Math.floor((intervals.length - 1) * value)];
      return {
        durationSeconds: elapsed / 1000,
        frames: intervals.length,
        fps: intervals.length * 1000 / elapsed,
        medianMs: percentile(.5),
        p95Ms: percentile(.95),
        over33ms: intervals.filter(ms => ms > 33.34).length,
      };
    };
  });
  for (let i = 0; i < 20; i++) {
    if ((await control(page, 'Új menet').count()) > 0) break;
    await page.keyboard.press(i % 3 === 0 ? 'ArrowLeft' : 'ArrowRight');
    await page.waitForTimeout(730);
    await page.keyboard.press('ArrowLeft');
    await page.waitForTimeout(530);
  }
  await see(page, 'Új menet');
  return page.evaluate(() => window.finishRaceTiming());
}

async function races(page) {
  await tap(page, 'Csillagfutam');
  const results = [];
  for (let round = 0; round < 3; round++) {
    await tap(page, round === 0 ? 'Indulás' : 'Új menet');
    results.push(await runRace(page));
  }
  assert(results.reduce((duration, run) => duration + run.durationSeconds, 0) >= 60,
    'At least 60 seconds of real gameplay frame sampling are required');
  return results;
}

async function timingWithoutRecorder(browser, origin, fixture, size) {
  const context = await browser.newContext({viewport: size, timezoneId: 'Europe/Budapest'});
  try {
    await context.route('**/*', route => {
      if (new URL(route.request().url()).origin === new URL(origin).origin) return route.continue();
      return route.abort();
    });
    await context.addInitScript(values => {
      for (const [key, value] of Object.entries(values)) localStorage.setItem(key, value);
    }, fixture);
    const page = await context.newPage();
    await page.goto(origin, {waitUntil: 'networkidle'});
    await tap(page, 'Játék');
    return await races(page);
  } finally {
    await context.close();
  }
}

async function identityRoutes(page) {
  await tap(page, 'Kiadás rögzítése');
  await type(page, /Megnevezés/, 'Szinhazjegy');
  await type(page, /Összeg/, '4800');
  await tap(page, 'Mentés');
  await page.waitForFunction(key => localStorage.getItem(key)?.includes('Szinhazjegy'), pref('identity_ledger_v1'));
  await shot(page, 'hu-penzugy');
  await page.waitForTimeout(3300);
  await tap(page, 'Vissza');

  await tap(page, 'Hétvégi terv');
  await tap(page, 'Terv szerkesztése');
  await type(page, /Saját cél/, 'Mozi baratokkal');
  await type(page, /Tervezett keret/, '12000');
  await tap(page, 'Mentés');
  await tap(page, 'Szombat');
  await page.waitForTimeout(2700);
  await tap(page, 'Vasárnap');
  await shot(page, 'hu-hetvege');
  await page.waitForTimeout(2700);
  await tap(page, 'Vissza');

  await tap(page, /Tükör · Menti Studio/);
  await tap(page, 'Ruházat');
  await tap(page, /Alap szett · extra/);
  await shot(page, 'hu-studio');
  await tap(page, 'Mentés');
  await page.waitForFunction(([identity,look]) => {
    const read = key => JSON.parse(JSON.parse(localStorage.getItem(key)));
    return read(identity)?.profile?.visual?.outfit === 'basic-alt' && read(look)?.active === false;
  }, [pref('identity_v22'),pref('complete_look_v1')]);
  await page.waitForTimeout(2600);
  await tap(page, 'Vissza');

  await openRoute(page, 'Világ');
  await openRoute(page, /Menti Club/, 'Menti Történetek');
  await openRoute(page, 'A foglalás', 'A foglalás');
  await tap(page, 'Piknik a téren');
  await shot(page, 'hu-tortenet');
  await page.waitForTimeout(5000);
  await tap(page, 'Vissza');
  await page.getByRole('heading', {name: 'Menti Történetek', exact: true}).waitFor();
  await tap(page, 'Vissza');
  await openRoute(page, 'Kezdőlap');
}

async function demonstrate(page) {
  // Mouse first, before enabling the OS-preferred reduced-motion semantics.
  await page.waitForFunction(() => [...document.querySelectorAll('video')]
    .some(video => video.currentSrc.includes('alive-review-welcome') && video.currentTime >= .2));
  await page.waitForTimeout(5500);
  await page.mouse.click(page.viewportSize().width / 2, 390);
  await page.waitForFunction(() => [...document.querySelectorAll('video')]
    .some(video => video.currentSrc.includes('alive-review-wink') && video.currentTime >= .2));
  await page.waitForTimeout(4800);
  await tap(page, /Kapcsold fel a lámpát/);
  await shot(page, 'otthon');
  await tap(page, /Szobadekoráció/);
  await tap(page, /Csillaglámpa/);
  await shot(page, 'dekoracio');
  await tap(page, 'Vissza');

  await tap(page, /Napi esemény/);
  await tap(page, 'Kipróbálom');
  await tap(page, /Kapcsold fel a lámpát/);
  await page.waitForTimeout(1200);
  await tap(page, 'Vissza');
  await tap(page, 'Elvégeztem');
  await shot(page, 'esemeny');
  await tap(page, 'Vissza');

  await tap(page, /Beszélgetés a kanapén/);
  await tap(page, 'Játékötlet');
  await tap(page, 'Élethelyzet');
  await tap(page, 'Pénteki terv');
  await page.waitForTimeout(2200);
  await tap(page, /Hang, stílus és emlékezet/);
  await tap(page, /Rendszerhangos felolvasás/);
  await tap(page, 'Rögzített hangminta');
  await page.waitForTimeout(3800);
  await shot(page, 'hang');
  await tap(page, 'Mentés');
  await tap(page, 'Vissza');

  await tap(page, /Persely és megtakarítások/);
  await tap(page, 'Új cél');
  await tap(page, 'Utazás');
  await type(page, /Cél neve/, 'Kirándulás a hegyekbe');
  await type(page, /Célösszeg/, '65000');
  await type(page, /Ténylegesen félretett pénz/, '12000');
  await tap(page, /Határidő/);
  await tap(page, 'OK');
  await tap(page, 'Mentés');
  await shot(page, 'szemelyes-cel');
  await tap(page, 'Vissza');

  await identityRoutes(page);
  await tap(page, 'Játék');
  await tap(page, 'Játék indítása');
  await tap(page, 'Gyakorlás');
  await tap(page, 'Tükörmód');
  await tap(page, 'Minta lejátszása');
  await shot(page, 'ritmus');
  await tap(page, 'Mehet');
  await page.keyboard.press('1');
  await page.waitForTimeout(1200);
  await tap(page, 'Vissza');
  await tap(page, 'Menti Emlékminta');
  await tap(page, /1\. Kör/);
  await tap(page, 'Minta indítása');
  await shot(page, 'emlekminta');
  await page.waitForTimeout(2700);
  await tap(page, /1\. Kör/);
  await page.waitForTimeout(1150);
  await tap(page, 'Vissza');

  return races(page);
}

(async () => {
  assert(out, 'MENTI_EVIDENCE_DIR is required');
  fs.mkdirSync(out, {recursive: true});
  const browser = await chromium.launch({
    executablePath: process.env.CHROME_BIN,
    headless: true,
    ignoreDefaultArgs: ['--mute-audio'],
    args: ['--no-sandbox', '--disable-dev-shm-usage', '--disable-background-timer-throttling',
      '--autoplay-policy=no-user-gesture-required'],
  });
  const size = {width: 480, height: 900};
  const context = await browser.newContext({
    viewport: size, timezoneId: 'Europe/Budapest',
    recordVideo: {dir: out, size},
  });
  const fixture = {
    ...seed('hu', 'boy'),
    [pref('complete_look_v1')]: encode({version: 1, active: true, look: 'boy-festival-v1'}),
    [pref('reduce_motion_v1')]: 'false',
    [pref('universe_mute_v1')]: 'false',
    [pref('savings_baseline_v1')]: '40000',
  };
  const identity = JSON.parse(JSON.parse(fixture[pref('identity_v22')]));
  identity.profile.name = 'Menti';
  fixture[pref('identity_v22')] = encode(identity);
  await context.route('**/*', route => {
    if (new URL(route.request().url()).origin === new URL(url).origin) return route.continue();
    return route.abort();
  });
  await context.addInitScript(values => {
    for (const [key, value] of Object.entries(values)) localStorage.setItem(key, value);
  }, fixture);
  const page = await context.newPage();
  page.setDefaultTimeout(23000);
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  const started = Date.now();
  try {
    await captureAudio(page);
    await page.clock.setFixedTime(new Date('2026-11-30T18:05:00+01:00'));
    await page.goto(url, {waitUntil: 'networkidle'});
    const audioOffset = (Date.now() - started) / 1000;
    await page.evaluate(() => window.completeAudio.start());
    const timing = await demonstrate(page);
    const remaining = 185000 - (Date.now() - started);
    if (remaining > 0) {
      await tap(page, 'Új menet');
      await page.waitForTimeout(remaining);
    }
    const observed = await page.evaluate(() => Object.fromEntries(Object.entries(localStorage)));
    assert.equal(observed[pref('drinks_v1')], fixture[pref('drinks_v1')]);
    assert.match(observed[pref('life_complete_room_v1')], /starLamp/);
    assert.match(observed[pref('savings_goals_v1')], /65000/);
    assert.match(observed[pref('identity_ledger_v1')], /4800/);
    assert.match(observed[pref('identity_stories_v1')], /bench/);
    assert.deepEqual(errors, []);
    const audio = await page.evaluate(() => window.completeAudio.stop());
    assert(audio.sounds.includes('voice-hu.mp4'), 'The real bundled voice sample must play');
    assert(audio.sounds.some(sound => sound.startsWith('beat-')), 'A game tone must play');
    const silent = await page.video().path();
    await context.close();
    const sound = path.join(out, 'demo-audio.webm');
    const demo = path.join(out, 'MennyiMent-5.0-vagatlan.webm');
    fs.writeFileSync(sound, Buffer.from(audio.bytes, 'base64'));
    const merged = spawnSync(process.env.MENTI_FFMPEG || 'ffmpeg', [
      '-v', 'error', '-y', '-i', silent, '-itsoffset', String(audioOffset),
      '-i', sound, '-map', '0:v:0', '-map', '1:a:0', '-c', 'copy', demo,
    ], {encoding: 'utf8'});
    if (merged.status !== 0) throw new Error('Could not mux the original recording and captured app audio: ' + merged.stderr);
    const duration = spawnSync('ffprobe', ['-v', 'error', '-show_entries', 'format=duration',
      '-of', 'default=noprint_wrappers=1:nokey=1', demo], {encoding: 'utf8'});
    const durationSeconds = Number(duration.stdout.trim());
    assert(durationSeconds >= 180 && durationSeconds <= 300, 'The uncut application demo must last between three and five minutes');
    fs.unlinkSync(silent);
    fs.unlinkSync(sound);
    const proof = {
      browser: browser.version(), platform: process.platform, durationSeconds,
      audio: audio.sounds, noJournalChanges: true,
      measurement: 'Chrome requestAnimationFrame during three Star Run rounds',
      timing,
    };
    fs.writeFileSync(path.join(out, 'complete-recording.json'), JSON.stringify(proof, null, 2));
    if (baseline) {
      const standard = {...fixture, [pref('universe_mute_v1')]: 'true'};
      const after = await timingWithoutRecorder(browser, url, standard, size);
      const before = await timingWithoutRecorder(browser, baseline, standard, size);
      fs.writeFileSync(path.join(out, 'complete-frames-comparison.json'), JSON.stringify({
        browser: browser.version(), platform: process.platform,
        measurement: 'Same viewport and runner, steady requestAnimationFrame sampling during Star Run without video recording',
        '4.1.1': before, '5.0.0': after,
      }, null, 2));
    }
  } catch (error) {
    try {
      await page.screenshot({path: path.join(out, 'complete-error.png')});
      console.error(await page.locator('body').ariaSnapshot());
    } catch (_) {
      // Retain the original failure if the context has already closed.
    }
    throw error;
  } finally {
    await browser.close();
  }
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
