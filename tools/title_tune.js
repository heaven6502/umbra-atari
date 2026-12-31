/* title_tune.js - music/umbra_title.json.hbs (a song of the Hardbass tracker) -> atari/gen/title_tune.asm; with a file name also a .wav: node title_tune.js [out.wav] */
const fs = require('fs'), U = __dirname + '/../', C = require(U + '../hardbass_tracker/core.js');
const { header, ...song } = JSON.parse(fs.readFileSync(U + 'music/umbra_title.json.hbs')), S = C.migrate(song), D = C.compile(S);
if (D.errors.length) throw Error(D.errors.join('\n')); if (!D.sid || D.tone) throw Error('the player in Umbra has the SID pulse, but no tones on channel 3');
fs.writeFileSync(U + 'atari/gen/title_tune.asm', C.incFile(D, S.title));
if (process.argv[2]) fs.writeFileSync(process.argv[2], C.wav(S));
