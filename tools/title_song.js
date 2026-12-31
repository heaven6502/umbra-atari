/* title_song.js - arranges the title tune of Umbra for the Hardbass tracker: node title_song.js
   Notes, chords and order come from original/source/data/music.inc. Result: music/umbra_title.json.hbs, a normal song for the tracker.
   Running it again overwrites changes made to that song in the tracker! */
const fs = require('fs'), U = __dirname + '/../', T = U + '../hardbass_tracker/', C = require(T + 'core.js');
const base = JSON.parse(fs.readFileSync(T + 'songs.json')).clouds, inst = n => JSON.parse(JSON.stringify(base.inst.find(i => i.name === n)));
/* ---- the melody: note numbers + 24 = MIDI, one row = one step */
const source = fs.readFileSync(U + 'original/source/data/music.inc', 'utf8');
const pattern = n => { const m = new RegExp(`^pat${n}:.*\\r?\\n((?:[ \\t]+DB.*\\r?\\n)+)`, 'm').exec(source); return m[1].match(/\d+/g).map(Number); };
function melody(n) { const rows = []; let len = 1; for (const v of pattern(n)) { if (v < 96) { rows.push([v + 24, len]); } else if (v >= 112 && v < 176) len = v - 111; else if (v === 176) rows.push([0, len]); } return rows; }
const CHORDS = { Am: [45, [57, 60, 64]], F: [41, [57, 60, 65]], C: [48, [55, 60, 64]], G: [43, [55, 59, 62]], Dm: [38, [57, 62, 65]], E: [40, [56, 59, 64]] }, names = Object.keys(CHORDS), minor = c => c.endsWith('m');
const root = { Am: 57, F: 53, C: 60, G: 55, Dm: 62, E: 52 };
/* ---- instruments and sounds: as in "Above the clouds (dream trance)". No glide, no voice samples */
const lead = { ...inst('Horizon'), name: 'Umbra lead' }, wide = { ...inst('Horizon'), name: 'Umbra lead 2', sid: { from: 18, to: 50, speed: 3 } };
const pluck = (name, v, d, sid) => ({ ...inst('Horizon'), name, vib: 0, sid, adsr: { a: 0, d, s: 0, r: 4, v }, env: Array.from({ length: d }, (_, i) => Math.max(1, Math.round(v - v * i / d))) });
const run_ = pluck('Chord run', 11, 14, { from: 25, to: 50, speed: 6 }), echo = pluck('Echo', 4, 8, { from: 25, to: 50, speed: 6 }), soft = pluck('Answer', 7, 10, { from: 25, to: 50, speed: 6 });
const sound = n => base.sounds.find(q => q.name === n);
const S = { format: 'hardbass-2', title: 'Umbra title (dream trance)', author: 'slvslvslv, arranged by Claude', step: 6, loop: 4, vib: base.vib, chords: [], vol: [15, 12, 11],
  harm: names.map(n => ({ bass: CHORDS[n][0], pad: CHORDS[n][1] })), inst: [lead, wide, soft, run_, echo], drums: base.drums,
  sounds: [sound('Kick'), sound('Cloud pump'), sound('Snare'), sound('Cruise bass'), { ...sound('Cloud layer'), frames: 24 }], bass: [], lead: [], drum: [], order: [] };
/* ---- patterns: K kick, S snare, p pumping bass with the chord (3 steps long), c short soft bass, L long chord */
const put = (list, p) => { const k = JSON.stringify(p); let i = list.findIndex(q => JSON.stringify(q) === k); if (i < 0) i = list.push(p) - 1; return i; };
const cells = text => [...text.replace(/ /g, '')], bass = text => put(S.bass, cells(text).map(c => ({ K: [0, 0], S: [2, 0], p: [1, 0], c: [3, 0], L: [4, 0], '.': 0 })[c]));
const drum = text => put(S.drum, cells(text).map(c => ({ h: 1, O: 2, C: 3, r: 4, w: 5, '.': 0 })[c]));
const BASS = { layer: 'L... ..L. .... L...', cruise: 'K.c. K.c. K.c. K.cc', pump: 'Kp.. Kp.. Kp.. Kp..', fill: 'Kp.. Kp.. K.S. SSSS', build: 'K... K... K.K. K.K.', roll: 'S.S. S.S. SSSS SSSS' };
const DRUM = { none: '.... .... .... ....', wind: 'w... .... .... ....', off: '..h. ..h. ..h. ..h.', open: 'h.Oh h.O. h.Oh h.O.', full: 'r.Oh C.Oh h.Oh C.Oh', build: 'h... h... h.h. hhhh' };
/* melody of a phrase, cut into bars. fill: long notes end early and the run of the chord answers, as the third voice does in the original */
function phrase(n, chords, fill, which = 0) {
  const row = new Array(64).fill(0); let t = 0;
  for (const [m, len] of melody(n)) {
    row[t] = m ? [which, m] : 'x';
    if (fill && len >= 7) for (let i = 4; i < len; i++) { const c = chords[t + i >> 4]; row[t + i] = [2, run(c)[t + i & 7]]; }
    t += len;
  }
  if (t !== 64) throw Error('phrase ' + n + ' has ' + t + ' rows'); return [0, 1, 2, 3].map(b => put(S.lead, row.slice(b * 16, b * 16 + 16)));
}
const run = c => (minor(c) ? [0, 7, 12, 15, 19, 15, 12, 7] : [0, 7, 12, 16, 19, 16, 12, 7]).map(d => root[c] + d);
/* the run of the third voice, in eighths; between them the echo of the note before */
let before = 0; const runBar = c => { const p = []; for (const m of run(c)) { p.push([3, m + 12], before ? [4, before] : 0); before = m + 12; } return put(S.lead, p); };
const add = (chords, leads, basses, drums) => chords.forEach((c, i) => S.order.push([bass(BASS[basses[i % basses.length]]), names.indexOf(c), leads[i], drum(DRUM[drums[i % drums.length]])]));
/* ---- the chords are those of the original */
const I = ['Am', 'F', 'C', 'G'], A1 = I, A2 = ['Am', 'F', 'Dm', 'E'], B1 = ['F', 'G', 'Am', 'Am'], B2 = ['F', 'G', 'C', 'E'];
add(I, I.map(runBar), ['layer'], ['wind', 'none']);                                                    // 0-3 start, once
add(I, I.map(runBar), ['cruise'], ['none', 'none', 'off', 'off']);                                     // 4-7
add(A1, phrase(2, A1), ['pump'], ['off']); add(A2, phrase(3, A2), ['pump', 'pump', 'pump', 'fill'], ['off']);                 // 8-15
add(A1, phrase(2, A1, true), ['pump'], ['open']); add(A2, phrase(3, A2, true), ['pump', 'pump', 'pump', 'fill'], ['open']);   // 16-23
add(B1, phrase(4, B1, false, 1), ['pump'], ['full']); add(B2, phrase(5, B2, false, 1), ['pump', 'pump', 'pump', 'fill'], ['full']);   // 24-31
add(I, I.map(runBar), ['layer'], ['wind', 'none']); add(I, I.map(runBar), ['cruise', 'cruise', 'build', 'roll'], ['off', 'off', 'build', 'build']);   // 32-39 quiet, then up again
add(A1, phrase(2, A1, true), ['pump'], ['full']); add(A2, phrase(3, A2, true), ['pump', 'pump', 'pump', 'fill'], ['full']);   // 40-47
const D = C.compile(C.migrate(S)); if (D.errors.length) throw Error(D.errors.join('\n'));
S.format = C.formatOf(S);
fs.writeFileSync(U + 'music/umbra_title.json.hbs', JSON.stringify({ header: { type: 'Hardbass tracker song', format: S.format, title: S.title, author: S.author }, ...S }));
console.log('bars', S.order.length, 'seconds', S.order.length * 16 * S.step / 50, 'frames of samples', D.chunks.length, 'patterns', D.pats.length, 'SID', D.sid, 'tones', D.tone);
