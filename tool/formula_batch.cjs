const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const context = vm.createContext({console});
for (const file of ['katex/katex.min.js', 'katex/contrib/mhchem.min.js', 'formula.js']) {
  vm.runInContext(fs.readFileSync(`web/${file}`, 'utf8'), context, {filename: file});
}
console.log('KaTeX', context.katex.version);
assert.equal(context.katex.version, '0.19.1');
const {samples} = require('../assets/formula_samples.json');
assert.equal(samples.length, 200);
let failed = 0;
for (const [category, rows] of Object.entries(Object.groupBy(samples, row => row.category))) {
  const ids = [];
  for (const {id, latex} of rows) {
    try {
      assert.match(context.linverseMath(latex), /class="katex-html"/);
    } catch (error) {
      ids.push(id);
      console.log(id, error.message);
    }
  }
  failed += ids.length;
  console.log(category, rows.length - ids.length, '/', rows.length, ids);
}
console.log('success', samples.length - failed, 'failed', failed);
process.exitCode = failed ? 1 : 0;
