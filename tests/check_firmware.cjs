const fs = require('fs');
const path = require('path');
const assert = require('assert');
const root = path.resolve(__dirname, '..');
const sketch = fs.readFileSync(path.join(root, 'wokwi_v1/sketch.ino'), 'utf8');
const diagram = JSON.parse(fs.readFileSync(path.join(root, 'wokwi_v1/diagram.json'), 'utf8'));
function extract(name) {
  const start = sketch.indexOf(name + '(');
  assert(start >= 0, name + ' missing');
  const open = sketch.indexOf('{', start);
  let depth = 1, i = open + 1;
  while (depth && i < sketch.length) {
    if (sketch[i] === '{') depth++;
    if (sketch[i] === '}') depth--;
    i++;
  }
  assert.equal(depth, 0);
  return sketch.slice(open + 1, i - 1)
    .replace(/\bunsigned long\b/g, 'let')
    .replace(/\bint\b/g, 'let')
    .replace(/(\d+)UL\b/g, '$1');
}
const band = new Function('cm', extract('alertBand'));
const pulse = new Function('band', 'now', extract('pulsePattern'));
for (const [cm, expected] of [[-1,0],[0,3],[2,3],[40,3],[40.1,2],[80,2],[80.1,1],[150,1],[150.1,0],[400,0]]) {
  assert.equal(band(cm), expected, 'band at ' + cm);
}
for (const [b, period] of [[1,1600],[2,1200],[3,900]]) {
  for (let t=0;t<period;t++) {
    const expected=Array.from({length:b},(_,i)=>i*170).some(s=>t>=s && t<s+80);
    assert.equal(pulse(b,t),expected,'pulse '+b+' at '+t);
    assert.equal(pulse(b,t+period),expected,'repeat '+b+' at '+t);
  }
}
assert.equal(pulse(0,100),false);
assert.equal(diagram.parts.filter(p=>p.type==='wokwi-hc-sr04').length,3);
const has=(a,b)=>diagram.connections.some(c=>(c[0]===a && c[1]===b)||(c[0]===b && c[1]===a));
for (const [id,trig,echo] of [['left',16,34],['center',17,35],['right',18,32]]) {
  assert(has(id+':TRIG','esp:'+trig));
  assert(has(id+':ECHO','esp:'+echo));
}
assert(has('motor:IN','esp:23'));
assert(has('mode:2','esp:26'));
assert(has('sos:1.l','esp:27'));
assert(has('esp:25','buzz:2'));
assert(has('esp:4','rs:1'));
console.log('PASS: proximity bands, pulse timing and Wokwi pin connections');

