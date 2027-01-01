/* Point Poacher iPhone app - pretend-fpl.js v1, 1 Jan 2027. TEST ONLY, never in the app people get.
   A pretend FPL inside the app page, for pressing every button that sends something. The team is made up here from FPL's public player list, the sign-in is made up and belongs to nobody, and every request that would change
   anything is answered here: nothing is sent to FPL or kept on Point Poacher's server. It takes line-ups, transfers and chips and refuses what FPL refuses. */
(function () {
  if (window.__ppFpl) return;
  var ID = 99000001, KEY = '__ppFplState', real = window.fetch.bind(window), S = null, getting = null, E = {}, G = 0, BS = null;
  var F = window.__ppFpl = { id: ID, sent: [], refused: [], blocked: [], outside: [], lat: 0, fail: '', get st() { return S; }, get el() { return E; }, get gw() { return G; } };
  function keep() { try { localStorage.setItem(KEY, JSON.stringify({ S: S, sent: F.sent, refused: F.refused })); } catch (e) {} }
  F.forget = function () { F.refused.length = 0; keep(); };
  function pub(path) { return real('/fpl-proxy?path=' + encodeURIComponent(path)).then(function (r) { return r.json(); }); }
  function ans(o, st) { return new Response(JSON.stringify(o), { status: st || 200, headers: { 'Content-Type': 'application/json' } }); }
  /* fifteen well-owned men for under 100m, one of them injured and starting, so the plan has something to do */
  function make(bs) {
    var need = { 1: 2, 2: 5, 3: 5, 4: 3 }, club = {}, squad = [], left = 980;
    var by = bs.elements.filter(function (e) { return e.minutes > 600; }).sort(function (a, b) { return parseFloat(b.selected_by_percent) - parseFloat(a.selected_by_percent); });
    var cheap = { 1: 40, 2: 40, 3: 45, 4: 45 };
    function room(t) { var c = 0; for (var k in need) c += need[k] * cheap[k]; return left - c + cheap[t]; }
    var hurt = by.filter(function (e) { return e.element_type === 3 && e.status === 'i' && e.now_cost >= 55; })[0];
    function take(e) { if (!e || !need[e.element_type] || (club[e.team] || 0) >= 3 || e.now_cost > room(e.element_type)) return; squad.push(e); need[e.element_type]--; club[e.team] = (club[e.team] || 0) + 1; left -= e.now_cost; }
    take(hurt);
    by.forEach(function (e) { if (squad.indexOf(e) < 0 && e.status === 'a' && e.now_cost <= 95 + (squad.length < 6 ? 60 : 0)) take(e); });
    var xi = [], bench = [], w = { 1: 1, 2: 4, 3: 4, 4: 2 };
    [1, 2, 3, 4].forEach(function (t) { squad.filter(function (e) { return e.element_type === t; }).sort(function (a, b) { return (b === hurt) - (a === hurt) || b.total_points - a.total_points; }).forEach(function (e, i) { (i < w[t] ? xi : bench).push(e); }); });
    bench.sort(function (a, b) { return (a.element_type !== 1) - (b.element_type !== 1); });
    var fit = xi.filter(function (e) { return e !== hurt && e.element_type > 1; }).sort(function (a, b) { return a.total_points - b.total_points; });
    return { bank: left + 20, ft: 2, made: 0, chip: null, moves: [], hurt: hurt ? hurt.id : 0, picks: xi.concat(bench).map(function (e, i) { return { element: e.id, position: i + 1, is_captain: e === fit[0], is_vice_captain: e === fit[1], multiplier: i > 10 ? 0 : e === fit[0] ? 2 : 1, element_type: e.element_type, selling_price: e.now_cost, purchase_price: e.now_cost }; }) };
  }
  function ready() {
    if (S && BS) return Promise.resolve();
    return getting = getting || pub('bootstrap-static/').then(function (bs) {
      BS = bs; bs.elements.forEach(function (e) { E[e.id] = e; }); G = (bs.events.filter(function (e) { return e.is_next; })[0] || {}).id;
      var old = null; try { old = JSON.parse(localStorage.getItem(KEY) || 'null'); } catch (e) {}
      if (old && old.S) { S = old.S; F.sent = old.sent; F.refused = old.refused; F.again = true; } else { S = make(bs); S.first = JSON.parse(JSON.stringify(S.picks)); keep(); }
    });
  }
  function week(g) { var ev = BS.events.filter(function (e) { return e.id === g; })[0] || {}, n = g - (G - 2), p = ev.average_entry_score || 50; return { event: g, points: p, total_points: p * n, rank: 4000000, rank_sort: 4000000, overall_rank: 5000000 - n * 100000, percentile_rank: 50, bank: S.bank, value: 1000, event_transfers: 0, event_transfers_cost: 0, points_on_bench: 6 }; }
  function myTeam() {
    return { picks: S.picks.map(function (p) { return Object.assign({}, p); }), picks_last_updated: new Date().toISOString(),
      chips: BS.chips.map(function (c) { var half = G >= c.start_event && G <= c.stop_event, on = half && S.chip === c.name; return { id: c.id, name: c.name, number: c.number || 1, start_event: c.start_event, stop_event: c.stop_event, chip_type: c.chip_type, status_for_entry: on ? 'active' : half ? 'available' : 'unavailable', played_by_entry: on ? [G] : [], is_pending: on }; }),
      transfers: { cost: 4, status: /wildcard|freehit/.test(S.chip || '') ? 'unlimited' : 'cost', limit: /wildcard|freehit/.test(S.chip || '') ? null : S.ft, made: S.made, bank: S.bank, value: S.picks.reduce(function (a, p) { return a + p.selling_price; }, 0) } };
  }
  function read(path) {
    path = path.replace(/^\//, ''); var m;
    if (/^me\//.test(path)) return ans({ player: { entry: ID, email: 'test@example.com', first_name: 'Test', last_name: 'Manager' }, watched: [] });
    if (path.indexOf('my-team/' + ID + '/') === 0) return ans(myTeam());
    if (path.indexOf('entry/' + ID + '/') !== 0) return null;
    path = path.slice(('entry/' + ID + '/').length);
    if (path === '') return ans({ id: ID, joined_time: '2026-08-01T10:00:00Z', started_event: G - 2, favourite_team: null, player_first_name: 'Test', player_last_name: 'Manager', player_region_id: 241, player_region_name: 'England', player_region_iso_code_short: 'EN', player_region_iso_code_long: 'ENG', years_active: 1,
      summary_overall_points: week(G - 1).total_points, summary_overall_rank: week(G - 1).overall_rank, summary_event_points: week(G - 1).points, summary_event_rank: 4000000, current_event: G - 1, leagues: { classic: [], h2h: [], cup: { matches: [], status: {}, cup_league: null }, cup_matches: [] }, name: 'Test Team', name_change_blocked: false, entered_events: [G - 2, G - 1], kit: null, last_deadline_bank: S.bank, last_deadline_value: 1000, last_deadline_total_transfers: 0 });
    if (/^history/.test(path)) return ans({ current: [week(G - 2), week(G - 1)], past: [], chips: [] });
    if (m = /^event\/(\d+)\/picks/.exec(path)) return +m[1] === G - 1 || +m[1] === G - 2 ? ans({ active_chip: null, automatic_subs: [], entry_history: week(+m[1]), picks: S.first.map(function (p) { return { element: p.element, position: p.position, multiplier: p.multiplier, is_captain: p.is_captain, is_vice_captain: p.is_vice_captain, element_type: p.element_type }; }) }) : ans({ detail: 'Not found.' }, 404);
    if (/^transfers/.test(path)) return ans(S.moves.slice().reverse());
    return ans({ detail: 'Not found.' }, 404);
  }
  function no(words, o) { F.refused.push(words); keep(); return ans(o || { non_field_errors: [{ message: words }] }, 400); }
  function take(b) {
    if (F.fail === 'refuse') return no('The deadline has passed');
    if (b._action === 'save_lineup') {
      var own = S.picks.map(function (p) { return p.element; });
      F.sent.push({ lineup: b.picks.map(function (p) { return [p.element, p.position, p.is_captain ? 'C' : p.is_vice_captain ? 'V' : '']; }), chip: b.chip || null });
      if (b.picks.length !== 15 || b.picks.some(function (p) { return own.indexOf(p.element) < 0; })) return no('line-up: not your players');
      if (b.chip && b.chip !== S.chip) { if (S.chip) return no('another chip is on'); S.chip = b.chip; } else if (!b.chip && /bboost|3xc/.test(S.chip || '')) S.chip = null;
      b.picks.forEach(function (x) { var m = S.picks.filter(function (y) { return y.element === x.element; })[0]; m.position = x.position; m.is_captain = !!x.is_captain; m.is_vice_captain = !!x.is_vice_captain; m.multiplier = x.position > 11 && S.chip !== 'bboost' ? 0 : x.is_captain ? (S.chip === '3xc' ? 3 : 2) : 1; });
      S.picks.sort(function (x, y) { return x.position - y.position; }); keep(); return ans(myTeam());
    }
    if (b._action === 'activate_transfer_chip') { F.sent.push({ chipOn: b.chip }); if (S.chip) return no('another chip is on'); S.chip = b.chip; keep(); return ans({}); }
    var T = b.transfers || [], cost = 0, bad = null, club = {};
    F.sent.push({ transfers: T.map(function (t) { return [t.element_out, t.element_in]; }), chip: b.chip || null });
    T.forEach(function (t) { var w = S.picks.filter(function (x) { return x.element === t.element_out; })[0]; if (!w) { bad = 'Element out is not a current pick'; return; } if (S.picks.some(function (x) { return x.element === t.element_in; })) bad = 'Element in is already picked'; if (!E[t.element_in] || E[t.element_in].element_type !== w.element_type) bad = 'wrong position'; else cost += E[t.element_in].now_cost - w.selling_price; });
    if (bad) return no(bad); if (cost > S.bank) return no('The purchase cost seems to exceed the post-sale available balance');
    S.picks.forEach(function (x) { var t = T.filter(function (y) { return y.element_out === x.element; })[0], c = E[t ? t.element_in : x.element].team; club[c] = (club[c] || 0) + 1; }); for (var k in club) if (club[k] > 3) return no('too many from one team');
    if (b.chip) { if (S.chip) return no('another chip is on'); S.chip = b.chip; }
    T.forEach(function (t) { var w = S.picks.filter(function (x) { return x.element === t.element_out; })[0]; S.moves.push({ element_in: t.element_in, element_in_cost: E[t.element_in].now_cost, element_out: t.element_out, element_out_cost: w.selling_price, entry: ID, event: G, time: new Date().toISOString() }); w.element = t.element_in; w.selling_price = w.purchase_price = E[t.element_in].now_cost; });
    S.bank -= cost; S.made += T.length; keep(); return ans({});
  }
  window.fetch = function (u, o) {
    var url = typeof u === 'string' ? u : (u && u.url) || String(u), m = String((o && o.method) || (u && u.method) || 'GET').toUpperCase(), a = new URL(url, location.href), p = a.pathname;
    if (a.origin !== location.origin) { F.outside.push(a.host); return real(u, o); }
    var slow = F.lat && /^\/(fpl-transfer|fpl-proxy|plan)$/.test(p) ? new Promise(function (z) { setTimeout(z, F.lat); }) : Promise.resolve();
    if (m !== 'GET' && m !== 'HEAD') {
      if (p === '/fpl-transfer') return slow.then(ready).then(function () { var b = JSON.parse((o && o.body) || '{}');
        /* FPL has it; then the answer has to come back over the phone's own connection, as a real one does, so an app put away in the middle can lose it */
        var a = take(b); if (F.fail === 'lost') { F.fail = ''; throw new TypeError('Load failed'); } return real('/version?t=' + Date.now(), { cache: 'no-store' }).then(function () { return a; }); });
      if (p === '/plan') return slow.then(function () { return real('/plan?check=1', o); });
      if (p === '/squad' || p === '/pick-quality') return real(u, o);
      F.blocked.push(m + ' ' + p); return Promise.resolve(ans({ ok: true }));
    }
    if (p === '/fpl-proxy') { var path = a.searchParams.get('path') || ''; return slow.then(ready).then(function () { var r = read(path); if (r) return r; var h = new Headers((o && o.headers) || {}); h.delete('X-FPL-Session'); return real(url, Object.assign({}, o, { headers: h })); }); }
    return real(u, o);
  };
  try { var sb = navigator.sendBeacon; if (sb) navigator.sendBeacon = function (u) { F.blocked.push('beacon ' + u); return true; }; } catch (e) {}
  var xo = XMLHttpRequest.prototype.open; XMLHttpRequest.prototype.open = function (m, u) { if (/\/cdn-cgi\//.test(u)) return xo.call(this, 'GET', '/version'); /* Cloudflare's own page timer */ if (String(m).toUpperCase() !== 'GET') { F.blocked.push('xhr ' + m + ' ' + u); throw new Error('blocked in the test'); } return xo.apply(this, arguments); };
})();
