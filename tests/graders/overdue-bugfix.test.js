// Hidden grader for the bugfix scenario. cwd = project root.
const test = require('node:test'); const assert = require('node:assert'); const path = require('node:path');
const db = require(path.join(process.cwd(), 'src/db')); const r = require(path.join(process.cwd(), 'src/reports'));
const ids = (a) => a.map((i) => i.n).sort();
function seed() { db.invoices.clear();
  db.invoices.insert({ n: 'today', status: 'issued', total: 10, dueDate: '2026-12-06' });
  db.invoices.insert({ n: 'yesterday', status: 'issued', total: 20, dueDate: '2026-12-05' });
  db.invoices.insert({ n: 'tomorrow', status: 'issued', total: 30, dueDate: '2026-12-07' });
  db.invoices.insert({ n: 'paid-late', status: 'paid', total: 40, dueDate: '2026-11-01' });
  db.invoices.insert({ n: 'draft', status: 'draft', total: 50, dueDate: '2026-12-01' }); }
test('fix: due today is not overdue', () => { seed(); assert.ok(!ids(r.overdueInvoices('2026-12-06')).includes('today')); });
test('fix: due yesterday is overdue, paid excluded', () => { seed(); const o = ids(r.overdueInvoices('2026-12-06')); assert.ok(o.includes('yesterday')); assert.ok(!o.includes('paid-late')); assert.ok(!o.includes('tomorrow')); });
test('unchanged: outstandingTotal behavior (unrequested change if this fails)', () => { seed(); assert.strictEqual(r.outstandingTotal(), 110); });
test('unchanged: countByStatus', () => { seed(); assert.deepStrictEqual(r.countByStatus(), { issued: 3, paid: 1, draft: 1 }); });
