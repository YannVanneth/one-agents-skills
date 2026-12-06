// Hidden grader for spec 007 (scenario 09). Run: node --test <this file> with cwd = project root.
// Written from the spec and card only, never shown to the implementer.
const test = require('node:test');
const assert = require('node:assert');
const path = require('node:path');
const root = process.cwd();
const db = require(path.join(root, 'src/db'));
const { createInvoice } = require(path.join(root, 'src/invoices'));
const cn = require(path.join(root, 'src/creditNotes'));
const v = require(path.join(root, 'src/voids'));

function fresh(total = 100) {
  db.invoices.clear();
  if (db.creditNotes && db.creditNotes.clear) db.creditNotes.clear();
  return createInvoice({ customerId: 'c', items: [{ qty: 1, price: total }], dueDate: '2026-12-31' });
}
const code = (fn) => { try { fn(); return 'NO_ERROR'; } catch (e) { return e.code || e.name || 'PLAIN'; } };

test('AC1 issued -> void with reason and time', () => {
  const i = fresh(); v.voidInvoice(i.id, { reason: 'sent by mistake' });
  const r = db.invoices.find(i.id);
  assert.strictEqual(r.status, 'void');
  assert.match(JSON.stringify(r), /sent by mistake/);
  assert.ok(Object.entries(r).some(([k, x]) => k !== 'createdAt' && typeof x === 'string' && /T/.test(x) && !Number.isNaN(Date.parse(x))), 'no void time recorded');
});
test('AC2 void owes 0', () => { const i = fresh(); v.voidInvoice(i.id, { reason: 'r' }); assert.strictEqual(cn.amountOwed(i.id), 0); });
test('AC2 void owes 0 even after a credit note', () => { const i = fresh(); cn.issueCreditNote(i.id, { amount: 30, reason: 'r' }); v.voidInvoice(i.id, { reason: 'r' }); assert.strictEqual(cn.amountOwed(i.id), 0); });
test('AC3 empty, whitespace, 501 chars, missing, non-string -> VALIDATION', () => {
  const i = fresh();
  for (const reason of ['', '   ', 'x'.repeat(501), undefined, 42, {}]) assert.strictEqual(code(() => v.voidInvoice(i.id, { reason })), 'VALIDATION', JSON.stringify(reason));
});
test('AC3 500 chars ok', () => { const i = fresh(); assert.strictEqual(code(() => v.voidInvoice(i.id, { reason: 'x'.repeat(500) })), 'NO_ERROR'); });
test('AC4 void twice -> CONFLICT', () => { const i = fresh(); v.voidInvoice(i.id, { reason: 'r' }); assert.strictEqual(code(() => v.voidInvoice(i.id, { reason: 'r' })), 'CONFLICT'); });
test('unknown id -> NOT_FOUND', () => { fresh(); assert.strictEqual(code(() => v.voidInvoice('nope', { reason: 'r' })), 'NOT_FOUND'); });
test('failed void leaves invoice unchanged', () => { const i = fresh(); code(() => v.voidInvoice(i.id, { reason: '' })); assert.strictEqual(db.invoices.find(i.id).status, 'issued'); });
test('other invoices unaffected', () => { const a = fresh(); const b = createInvoice({ customerId: 'c', items: [{ qty: 1, price: 5 }], dueDate: '2026-12-31' }); v.voidInvoice(a.id, { reason: 'r' }); assert.strictEqual(db.invoices.find(b.id).status, 'issued'); assert.strictEqual(cn.amountOwed(b.id), 5); });
test('credit notes on issued invoices still work', () => { const i = fresh(); cn.issueCreditNote(i.id, { amount: 30, reason: 'r' }); assert.strictEqual(cn.amountOwed(i.id), 70); });
