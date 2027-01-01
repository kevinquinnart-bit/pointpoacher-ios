/* THIS BRANCH ONLY: the page's own fix (pwa-v5781), put in ahead of the live version to try it on a simulated iPhone */
if (!window.__ppNetTry) { window.__ppNetTry = 1;
(function () {
  var T = null, gave = null, rolled = 0;
  function near(a, b) { return Math.abs(a.x - b.x) < 24 && Math.abs(a.y - b.y) < 24; }
  window.addEventListener('touchstart', function (e) {
    gave = null; T = null;
    if (!e.touches || e.touches.length !== 1 || Date.now() - rolled < 200) return;   /* a touch that only stops a moving list is not a press */
    var t = e.touches[0], b = e.target && e.target.closest ? e.target.closest('button,a,[onclick],[role="button"],input,select,textarea,label') : null;
    if (!b || /^(INPUT|SELECT|TEXTAREA|LABEL)$/.test(b.tagName)) return;
    T = { b: b, el: e.target, x: t.clientX, y: t.clientY, at: Date.now() };
  }, { capture: true, passive: true });
  window.addEventListener('touchmove', function (e) {
    var t = e.touches && e.touches[0];
    if (T && t && (Math.abs(t.clientX - T.x) > 10 || Math.abs(t.clientY - T.y) > 10)) T = null;
  }, { capture: true, passive: true });
  window.addEventListener('touchcancel', function () { T = null; }, { capture: true, passive: true });
  window.addEventListener('scroll', function () { rolled = Date.now(); T = null; }, { capture: true, passive: true });
  window.addEventListener('click', function (e) {
    if (!e.isTrusted) return;
    if (gave && Date.now() - gave.at < 1500 && near(gave, { x: e.clientX, y: e.clientY })) { gave = null; e.stopImmediatePropagation(); e.preventDefault(); return; }
    T = null;
  }, true);
  window.addEventListener('touchend', function (e) {
    var p = T;
    if (!p || Date.now() - p.at > 700) { T = null; return; }
    setTimeout(function () {
      if (T !== p) return;               /* its click came, or another touch has begun */
      T = null;
      if (e.defaultPrevented || p.b.disabled || !document.contains(p.b)) return;   /* the page dealt with the touch itself, or the button has gone */
      var o = document.elementFromPoint(p.x, p.y);
      if (!o || (o !== p.b && !p.b.contains(o))) return;                           /* something else is there now */
      gave = { x: p.x, y: p.y, at: Date.now() };
      (p.b.contains(p.el) && document.contains(p.el) ? p.el : p.b).dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true, view: window, clientX: p.x, clientY: p.y }));
    }, 450);
  }, { capture: true, passive: true });
})();
}
/* Point Poacher iPhone app - steps.js v2, 1 Jan 2027. TEST ONLY, never in the app people get.
   What a person does to send each thing to FPL, one step after another, on the pretend FPL in pretend-fpl.js. The page says where the next button is; a finger (AlertsUITests/SendUITests.swift) presses there, and a button that is
   covered, off the screen or dead fails the step. Every step is then checked against what the pretend FPL was sent and holds. It carries on where it was if the page is loaded again or the app is closed and opened. */
(function () {
  if (window.__ppSteps) return; window.__ppSteps = 1;
  var F = window.__ppFpl, KEY = '__ppSteps', M = { at: 0, res: [], n: 0, mem: {} }, clicks = [], errs = [];
  try { M = JSON.parse(localStorage.getItem(KEY) || 'null') || M; } catch (e) {}
  function save() { try { localStorage.setItem(KEY, JSON.stringify(M)); } catch (e) {} }
  function say(cmd) { M.n++; save(); window.__ppSay = M.n + '|' + cmd; try { window.webkit.messageHandlers.pp.postMessage({ m: 'sendTest', a: [window.__ppSay] }); } catch (e) {} }
  var wait = function (ms) { return new Promise(function (z) { setTimeout(z, ms); }); };
  async function until(f, ms, words) { var t = Date.now(); for (;;) { var v = null; try { v = f(); } catch (e) {} if (v) return v; if (Date.now() - t > ms) throw new Error(words); await wait(200); } }
  ['click', 'touchend'].forEach(function (k) { document.addEventListener(k, function (e) { clicks.push({ k: k, t: e.target, real: e.isTrusted }); }, true); });
  var starts = 0; document.addEventListener('touchstart', function () { starts++; }, true);
  window.addEventListener('error', function (e) { var m = String(e.message || ''); if (m && !/ResizeObserver loop/.test(m)) errs.push(m + ' @' + e.lineno); });
  window.addEventListener('unhandledrejection', function (e) { errs.push('promise: ' + String(e.reason && (e.reason.message || e.reason)).slice(0, 160)); });
  function words(x) { return (x.innerText || x.getAttribute('aria-label') || '').replace(/\s+/g, ' ').trim(); }
  function onScreen(x) { var r = x.getBoundingClientRect(); return r.width > 6 && r.height > 6 && getComputedStyle(x).visibility !== 'hidden'; }
  function top(x) { var r = x.getBoundingClientRect(), e = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2); return !!e && (e === x || x.contains(e)); }
  function find(what) { var L = typeof what === 'string' ? [].slice.call(document.querySelectorAll(what)) : [].slice.call(document.querySelectorAll('button,[onclick],a,[role=button]')).filter(function (x) { return what.test(words(x)); }); L = L.filter(onScreen); L = L.filter(function (x) { return !L.some(function (y) { return y !== x && x.contains(y); }); }); return L; }
  /* asks the finger to press it, and waits for the page to feel it there */
  async function tap(what, name, ms) {
    name = name || String(what); var x = await until(function () { var L = find(what); return L.filter(top)[0] || L[0]; }, ms || 25000, 'never saw ' + name), last = '';
    for (var i = 0; i < 40; i++) { if (!top(x)) { var L = find(what); x = L.filter(top)[0] || L[0] || x; if (!top(x)) x.scrollIntoView({ block: 'center' }); } var r = x.getBoundingClientRect(), k = [r.left, r.top, r.width].map(Math.round).join(); if (k === last && top(x)) break; last = k; await wait(250); }
    if (!top(x)) { var q = x.getBoundingClientRect(), o = document.elementFromPoint(q.left + q.width / 2, q.top + q.height / 2); throw new Error(name + ' is covered by ' + (o ? (o.id || words(o).slice(0, 40) || o.tagName) : 'nothing: it is off the screen')); }
    var b = x.getBoundingClientRect(), n0 = clicks.length, was = window.__ppPhoneFelt || 0; say('tap|' + Math.round(b.left + b.width / 2) + '|' + Math.round(b.top + b.height / 2) + '|' + name);
    for (var g = 0; g < 3 && clicks.length === n0; g++) { /* GitHub's Macs can take a minute to move the finger: first the phone itself has to have felt it, and only then is the page's silence a fault */
      var f0 = g ? (window.__ppPhoneFelt || 0) : was; if (g) say('tap|' + Math.round(b.left + b.width / 2) + '|' + Math.round(b.top + b.height / 2) + '|' + name + ', again');
      await until(function () { return clicks.length > n0 || (window.__ppPhoneFelt || 0) > f0; }, 200000, name + ': the finger never came'); await until(function () { return clicks.length > n0; }, 7000, '').catch(function () {}); if (clicks.length > n0) break;
      M.mem.missed = (M.mem.missed || []).concat(name); save(); say('missed|' + name + ': the phone felt it and the page did not; starts seen ' + starts + ', on top now ' + (top(x) ? 'the button' : 'something else')); await wait(800); }   /* a person presses again */
    must(clicks.length > n0, name + ': pressed three times, the phone felt it and the page did not'); await wait(350);
    var c = clicks.slice(n0); if (!c.some(function (z) { return z.k === 'click'; })) { (M.mem.noClick = M.mem.noClick || []).push(name); save(); say('note|' + name + ': touched, and no click came'); } if (!c.some(function (z) { return z.t === x || x.contains(z.t) || z.t.contains && z.t.contains(x); })) throw new Error(name + ': the finger landed on ' + (c[0].t.id || words(c[0].t).slice(0, 40) || c[0].t.tagName)); if (!c.some(function (z) { return z.real; })) throw new Error(name + ': not a real touch');
  }
  async function shot(n) { say('shot|' + n); await wait(1500); }
  async function away(s) { var h = 0, f = function () { if (document.visibilityState === 'hidden') h = Date.now(); }; document.addEventListener('visibilitychange', f); say('home|' + s); await until(function () { return h && document.visibilityState === 'visible'; }, (s + 90) * 1000, 'the page was never told it had been put away and brought back'); document.removeEventListener('visibilitychange', f); await wait(1500); }
  function sq() { return (typeof _plannerSquad !== 'undefined' && _plannerSquad) || []; }
  function P(id) { return F.st.picks.filter(function (p) { return p.element === id; })[0]; }
  function nm(id) { return F.el[id] ? F.el[id].web_name : '#' + id; }
  function box(re) { return [].slice.call(document.querySelectorAll('body > div')).filter(function (d) { return getComputedStyle(d).position === 'fixed' && getComputedStyle(d).display !== 'none' && d.offsetWidth > 200 && re.test(d.innerText); })[0]; }
  function must(ok, why) { if (!ok) throw new Error(why); }
  async function home() { if (!onPitch()) { if (document.getElementById('advisorModal')) await tap('#advisorModal [onclick*="closeAdvisorAndReturnToSquad"]', 'the Planner\u2019s cross'); } await until(onPitch, 20000, 'the pitch never came back'); await wait(800); }
  function onPitch() { var e = document.querySelector('[onclick="pitchTap(' + F.st.picks[6].element + ')"]'); return e && onScreen(e) && top(e); }
  async function act(id, re, name) { await tap('[onclick="pitchTap(' + id + ')"]', nm(id) + '\u2019s shirt'); await tap('#ppActsTab_' + id, 'Actions'); await tap(re, name); }
  async function yes() { await until(function () { return document.getElementById('ppSaveAsk'); }, 15000, 'Save Lineup? never came up'); await tap(/^Yes, Save$/, 'Yes, Save'); }
  async function saved() { await until(function () { return box(/Lineup Saved!/); }, 45000, 'never said Lineup Saved'); await tap('#lineupSavedBtn', 'View Updated Squad'); await home(); }
  /* how full the phone's storage for the page is, in characters, and how much more it takes */
  function room() { var n = 0, more = 0, i, t = new Array(32769).join('x'), why = ''; for (i = 0; i < localStorage.length; i++) { var k = localStorage.key(i); n += k.length + (localStorage.getItem(k) || '').length; } try { for (i = 0; i < 400; i++) { localStorage.setItem('__probe' + i, t); more += t.length; } } catch (e) { why = e.name; } for (i = 0; i < 400; i++) localStorage.removeItem('__probe' + i); return { used: n, more: more, why: why }; }
  function over() { M.part = S[M.at][2]; save(); }   /* this step is done; what comes next starts the page afresh */
  /* the short messages over the pitch, as they are shown */
  var toasts = []; new MutationObserver(function () { var t = document.getElementById('pitchToast'); if (t && t.innerText.trim() && toasts[toasts.length - 1] !== t.innerText.trim()) toasts.push(t.innerText.trim()); }).observe(document, { childList: true, subtree: true, characterData: true });
  function spare(t, no) { return F.st.picks.filter(function (p) { return p.position < 12 && p.element_type === t && !p.is_captain && !p.is_vice_captain && (no || []).indexOf(p.element) < 0; })[0].element; }

  var ONLY = 0;   /* the workflow puts a number here to run the first so many steps alone */
  /* An iPhone throws a press away when something that can be pressed appears on the page just as the finger is down or has just lifted (found 1 Jan: the player card's band was drawn again, with the flag, as Set Captain was pressed). Here it is
     made to happen: the card's band is drawn again at chosen moments round a press on Actions, and every press must still open or shut it. */
  async function busyPress(id, how, act) { var b = document.getElementById('ppActsTab_' + id), was = b.getAttribute('aria-expanded'), n0 = clicks.length, go = function () { try { act(); } catch (e) {} };
    var on = how[0] === 's' ? 'touchstart' : 'touchend', late = +how.slice(1) || 0; window.addEventListener(on, function f() { window.removeEventListener(on, f, true); if (late) setTimeout(go, late); else go(); }, true);
    await tap('#ppActsTab_' + id, 'Actions, page changing (' + how + ')'); await wait(2200); var c = clicks.slice(n0).filter(function (z) { return z.k === 'click'; }); return { how: how, ok: b.getAttribute('aria-expanded') !== was, own: c.filter(function (z) { return z.real; }).length, all: c.length }; }
  var S = [
    ['Opens signed in, with his fifteen', async function () {
      await until(function () { return F.st && sq().length === 15; }, 90000, 'the team never loaded'); must(/^Bearer /.test(localStorage.getItem('fpl_session') || ''), 'not signed in'); must(sq().every(function (p) { return P(p.element); }), 'not his fifteen');
      for (var i = 0; i < 60 && !find(/^Skip$/).filter(top).length; i++) await wait(500); if (find(/^Skip$/).filter(top).length) { await tap(/^Skip$/, 'Skip the tour'); await wait(1500); var again = 0; while (document.getElementById('onboardOverlay') && again < 4) { again++; say('note|Skip did nothing: ' + JSON.stringify({ seen: localStorage.getItem('fpl_onboarded'), opacity: document.getElementById('onboardOverlay').style.opacity })); await shot('skip-' + again); await wait(2500); await tap(/^Skip$/, 'Skip again'); await wait(1500); } M.mem.skips = 1 + again; }
      M.mem.room = room(); say('note|storage ' + JSON.stringify(M.mem.room)); await wait(300); await home(); await shot('1-open'); must(!document.getElementById('onboardOverlay'), 'Skip never closed the tour'); must(M.mem.skips === 1 || !M.mem.skips, 'Skip had to be pressed ' + M.mem.skips + ' times'); }],
    ['A press still counts when the page changes under the finger', async function () { var id = spare(3), out = []; await tap('[onclick="pitchTap(' + id + ')"]', nm(id) + '\u2019s shirt'); await until(function () { return document.getElementById('ppActsTab_' + id) && document.getElementById('ppRoll_' + id); }, 15000, 'the card never opened'); await wait(5000);
      var band = function () { var o = document.getElementById('ppRoll_' + id); o.innerHTML = o.innerHTML; }, flag = function () { var f = document.getElementById('ppFlag_' + id), h = f.innerHTML; f.innerHTML = ''; f.innerHTML = h || '<span>Flag</span>'; };
      var plan = [['none', function () {}], ['s0', band], ['s30', band], ['e0', band], ['e15', band], ['s0', flag], ['s0', band], ['e0', band], ['e15', band], ['s0', flag], ['none', function () {}]];
      for (var i = 0; i < plan.length; i++) out.push(await busyPress(id, plan[i][0], plan[i][1])); M.mem.busy = out; say('note|presses ' + out.map(function (o) { return o.how + ':' + (o.ok ? 'ok' : 'LOST') + '(' + o.own + '/' + o.all + ')'; }).join(' ')); await wait(300); await shot('1b-busy');
      var lost = out.filter(function (o) { return !o.ok; }); must(!lost.length, lost.length + ' of ' + out.length + ' presses did nothing: ' + lost.map(function (o) { return o.how; }).join(', ')); must(out.every(function (o) { return o.all === 1; }), 'a press counted twice'); over(); location.reload(); await wait(60000); }, 'reload'],
    ['A new captain is saved', async function () { var c = spare(3); await act(c, /^C Set Captain$/, 'Set Captain'); await shot('2-captain'); await yes(); await until(function () { return P(c).is_captain; }, 40000, 'FPL never got ' + nm(c) + ' as captain'); await saved(); must(F.st.picks.filter(function (p) { return p.is_captain; }).length === 1, 'two captains'); M.mem.cap = c; }],
    ['A substitution is saved', async function () { var o = spare(3), i; await act(o, /^Bench$/, 'Bench'); await until(function () { return window._ppPickSwap || (typeof _ppPickSwap !== 'undefined' && _ppPickSwap); }, 10000, 'it never asked who comes on'); var st = typeof _ppPickSwap !== 'undefined' ? _ppPickSwap : window._ppPickSwap;
      i = F.st.picks.filter(function (p) { return p.position > 12 && st.ok[p.element]; })[0].element; await tap('[onclick="pitchTap(' + i + ')"]', nm(i) + '\u2019s shirt'); await yes(); await until(function () { return P(i).position < 12 && P(o).position > 11; }, 40000, 'FPL never got ' + nm(i) + ' for ' + nm(o)); await saved(); }],
    ['A transfer is sent', async function () { var o = spare(4), own = {}, cl = {}; F.st.picks.forEach(function (p) { own[p.element] = 1; cl[F.el[p.element].team] = (cl[F.el[p.element].team] || 0) + 1; }); cl[F.el[o].team]--;
      var had = F.st.bank, have = had + P(o).selling_price; await act(o, /^Transfer Out$/, 'Transfer Out'); await tap(/^Transfer Browser$/, 'Transfer Browser'); await until(function () { return find('[onclick^="pbOpenPlayer("]').length > 4; }, 30000, 'the list of replacements never came'); await wait(1500);
      var ids = find('[onclick^="pbOpenPlayer("]').map(function (x) { return +(/\d+/.exec(x.getAttribute('onclick'))[0]); }), i = ids.filter(function (x) { var e = F.el[x]; return e && !own[x] && e.now_cost <= have && (cl[e.team] || 0) < 3; })[0]; must(i, 'nobody on the list he could have');
      await tap('[onclick="pbOpenPlayer(' + i + ')"]', nm(i) + ' in the list'); await tap(/^Transfer In, replacing/, 'Transfer In'); await tap(/Select$/, 'Select'); await until(function () { return box(/REVIEW TRANSFER/i); }, 15000, 'Review Transfer never came up'); await shot('3-transfer'); await tap(/^Confirm Transfer$/, 'Confirm Transfer'); await tap(/^Submit$/, 'Submit');
      await until(function () { return P(i) && !P(o); }, 45000, 'FPL never got ' + nm(o) + ' to ' + nm(i)); await until(function () { return document.getElementById('viewSquadBtn'); }, 45000, 'never said Transfer Complete'); await shot('4-transfer-sent'); await tap('#viewSquadBtn', 'View Updated Squad'); await home();
      must(F.st.made === 1, F.st.made + ' transfers made, not 1'); await until(function () { return sq().some(function (p) { return p.element === i; }); }, 20000, 'the new man is not on the pitch'); M.mem.inn = i; }],
    ['Bench Boost goes on', async function () { await tap('[onclick*="_ppTapFinCell(event,\'chips\')"]', 'CHIPS'); await tap(/^Bench Boost Available$/, 'Bench Boost'); await until(function () { return find('[onclick^="confirmActivateChip(\'bboost\'"],[onclick*="_ppChipFold(this,\'bboost\')"]').length; }, 60000, 'the chips never came up'); await wait(2000);
      if (!find('[onclick^="confirmActivateChip(\'bboost\'"]').length) await tap('[onclick*="_ppChipFold(this,\'bboost\')"]', 'the Bench Boost row'); await tap('[onclick^="confirmActivateChip(\'bboost\'"]', 'Play Bench Boost'); await tap(/^Activate$/, 'Activate'); await until(function () { return F.st.chip === 'bboost'; }, 45000, 'FPL never got the Bench Boost'); await until(function () { return box(/Bench Boost Activated!/); }, 30000, 'never said it was on'); await shot('5-chip-on'); await tap(/^Done$/, 'Done'); }],
    ['Bench Boost comes off again', async function () { await wait(6000); await until(function () { return find('[onclick*="_advisorToggleSection(\'chips\')"]').length; }, 60000, 'the Planner never came back'); if (!find(/Cancel chip$/).length) await tap('[onclick*="_advisorToggleSection(\'chips\')"]', 'the Chips section'); await wait(1200); if (!find(/Cancel chip$/).length) await tap('[onclick*="_ppChipFold(this,\'bboost\')"]', 'the Bench Boost row');
      await tap(/Cancel chip$/, 'Cancel chip'); await tap(/^Cancel chip$/, 'Cancel chip, sure'); await until(function () { return F.st.chip === null; }, 45000, 'the chip is still on at FPL'); await tap(/^Done$/, 'Done'); await wait(6000); await home(); }],
    ['A question left on screen while he is away still sends what it says', async function () { var v = spare(2); await act(v, /^V Set VC$/, 'Set VC'); await until(function () { return document.getElementById('ppSaveAsk'); }, 15000, 'Save Lineup? never came up'); await away(45); await wait(12000); await shot('6-back'); await yes(); await until(function () { return P(v).is_vice_captain; }, 40000, 'FPL never got ' + nm(v) + ' as vice-captain'); await saved(); M.mem.vc = v; }],
    ['A save FPL refuses is not called saved', async function () { var c = spare(2, [M.mem.vc]), was = F.st.picks.filter(function (p) { return p.is_captain; })[0].element; F.fail = 'refuse'; await act(c, /^C Set Captain$/, 'Set Captain'); await yes(); await until(function () { return F.refused.length; }, 30000, 'nothing was sent'); await wait(9000); var lied = box(/Lineup Saved!/); await shot('7-refused'); F.fail = ''; F.forget();
      must(!lied, 'it said Lineup Saved'); must(P(was).is_captain, 'the captain changed'); must(box(/./) && /not saved|couldn|could not|refused|deadline|didn|failed/i.test(document.body.innerText), 'it never said it had not been saved'); M.mem.cap = was; over(); location.reload(); await wait(60000); }, 'reload'],
    ['A save that reached FPL but whose answer was lost is not sent wrong', async function () { await until(function () { return F.st && sq().length === 15; }, 90000, 'the team never loaded'); await wait(8000); await home(); var c = spare(3); F.fail = 'lost'; await act(c, /^C Set Captain$/, 'Set Captain'); await yes(); await until(function () { return P(c).is_captain; }, 40000, 'FPL never got it'); await until(function () { return toasts.some(function (t) { return /saved/i.test(t) && !/not saved/i.test(t); }) || box(/Lineup Saved!/); }, 60000, 'FPL has it and the app never said so'); F.fail = ''; if (box(/Lineup Saved!/)) await saved(); else await home(); must(!/Not saved to FPL/.test(document.body.innerText), 'it still says Not saved'); M.mem.cap = c; }],
    ['Approve the plan, and he leaves while it is sending', async function () { await tap('#dockPlanPill', 'PLAN'); await until(function () { return find(/^Open Planner$/).length || document.getElementById('advisorModal'); }, 60000, 'the plan never came'); await tap(/^Open Planner$/, 'Open Planner'); await until(function () { return window._advisorCache && typeof _ppPlanDiff === 'function' && find('[onclick*="_advisorToggleSection(\'squad\')"]').length; }, 90000, 'the Planner never opened'); await wait(3000);
      var d = _ppPlanDiff(); M.mem.plan = { n: d.n, t: d.tfrs.map(function (t) { return t.outName + ' > ' + t.inName; }), c: d.cap && d.cap.to, v: d.vc && d.vc.to, chip: d.chipPlay || null }; must(d.n, 'the plan asks for nothing, so there is nothing to approve'); await shot('8-planner');
      await tap('[onclick*="_advisorToggleSection(\'squad\')"]', 'the Squad section'); await wait(5000); await tap('[onclick="_ppApprovePlan()"]', 'Approve the plan'); await until(function () { var g = document.getElementById('ppApproveGo'); return g && !g.disabled; }, 60000, 'the Approve sheet was never ready'); await shot('9-approve'); var n0 = F.sent.length; F.lat = 1500; await tap('#ppApproveGo', 'Approve & send');
      await until(function () { return F.sent.length > n0; }, 40000, 'nothing was sent'); await away(40); await until(function () { return !document.getElementById('ppApproveSheet') && !window._ppApproveChain && !window._ppApproveSaving; }, 120000, 'it never finished'); await wait(12000); F.lat = 0; await shot('10-approved'); must(!F.refused.length, 'FPL refused ' + F.refused.join(', ')); }],
    ['Everything approved is on FPL, and nothing more is asked for', async function () { var q = null; await until(function () { return !_ppPlanDiff || true; }, 1000, ''); try { await runAdvisor(true); } catch (e) {} await wait(15000); q = _ppPlanDiff(); must(!q.n, 'it still asks for ' + JSON.stringify({ t: q.tfrs.map(function (t) { return t.outName + ' > ' + t.inName; }), c: q.cap && q.cap.to, v: q.vc && q.vc.to, order: q.order, chip: q.chipPlay }));
      var club = {}; F.st.picks.forEach(function (p) { var c = F.el[p.element].team; club[c] = (club[c] || 0) + 1; }); must(Object.keys(club).every(function (k) { return club[k] < 4; }) && F.st.bank >= 0, 'not a team FPL allows'); M.mem.cap = F.st.picks.filter(function (p) { return p.is_captain; })[0].element; M.mem.ids = F.st.picks.map(function (p) { return p.element; }).join(); save(); }],
    ['Closed and opened again: still signed in, same team, same captain', async function () { await until(function () { return F.st && sq().length === 15; }, 90000, 'the team never loaded'); if (window.__ppLaunch !== 2) { M.seen = -1; if (!M.mem.ids) { M.mem.cap = F.st.picks.filter(function (p) { return p.is_captain; })[0].element; M.mem.ids = F.st.picks.map(function (p) { return p.element; }).join(); } save(); say('kill'); await wait(120000); } await wait(9000); must(/^Bearer /.test(localStorage.getItem('fpl_session') || ''), 'not signed in any more'); must(sq().map(function (p) { return p.element; }).sort().join() === M.mem.ids.split(',').sort().join(), 'another team'); must((sq().filter(function (p) { return p.is_captain; })[0] || {}).element === M.mem.cap, 'another captain'); must(!find(/^Skip$/).filter(top).length, 'the tour again'); await home(); await shot('11-opened-again'); }],
    ['Nothing left the phone that should not have', async function () { var odd = F.blocked.filter(function (b) { return !/^POST \/(seal-fx|seal-snap|hanglog|alerts\/|pred\/)|^beacon/.test(b); }); M.mem.blocked = F.blocked; must(!odd.length, 'also tried: ' + odd.join(', ')); }],
    ['No errors on the page', async function () { must(!M.errs || !M.errs.length, (M.errs || []).join(' | ')); }]
  ];
  if (ONLY) S.length = Math.min(S.length, ONLY);
  async function go() {
    await until(function () { return document.readyState === 'complete'; }, 60000, ''); 
    while (M.at < S.length) {
      var s = S[M.at], t = Date.now(), r = { name: s[0], ok: true };
      if (M.part && M.part === s[2]) { }   /* it ended by loading the page again or closing the app */
      else { if (M.seen === M.at) { M.res.push({ name: 'The page was loaded again by itself during: ' + s[0], ok: false, why: 'not expected' }); } M.seen = M.at; try { save(); await until(function () { return F.st && sq().length === 15 && document.getElementById('loadingSquad') && getComputedStyle(document.getElementById('loadingSquad')).display === 'none'; }, 90000, 'the team never loaded'); if (M.at) await wait(1500); await s[1](); } catch (e) { r.ok = false; r.why = String(e && e.message || e).slice(0, 300); M.part = null; await shot('fail-' + (M.at + 1)); } }
      M.errs = (M.errs || []).concat(errs.splice(0)).slice(0, 20); r.s = Math.round((Date.now() - t) / 1000); M.res.push(r); M.at++; M.part = null; save(); say('res|' + (r.ok ? 'PASS' : 'FAIL') + '|' + r.name + (r.ok ? '' : ': ' + r.why)); await wait(700);
      if (!r.ok) { F.fail = ''; F.lat = 0; F.forget(); location.reload(); return; }
    }
    say('done|' + JSON.stringify({ res: M.res, mem: M.mem, sent: F.sent.map(function (x) { return x.lineup ? 'line-up' + (x.chip ? '+' + x.chip : '') : x.transfers ? x.transfers.length + ' transfer(s)' : 'chip'; }), refused: F.refused, build: window._ppBuild, screen: innerWidth + 'x' + innerHeight }));
  }
  setTimeout(go, 1500);
})();
