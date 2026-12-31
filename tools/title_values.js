/* title_values.js <frames> - what the tracker calculates for the title song, one line per frame: AUDF1 AUDF2 AUDC2 AUDF3 AUDC3, half waves, first samples */
const fs = require('fs'), U = __dirname + '/../', C = require(U + '../hardbass_tracker/core.js'); const { header, ...song } = JSON.parse(fs.readFileSync(U + 'music/umbra_title.json.hbs'));
const P = new C.Player(C.compile(C.migrate(song))), o = []; for (let i = 0; i < +process.argv[2]; i++) { const r = P.frame(); o.push({ n: r.n, v: r.v, f: r.f, a: r.a, p: r.p, c: [...r.c] }); } console.log(JSON.stringify(o));
