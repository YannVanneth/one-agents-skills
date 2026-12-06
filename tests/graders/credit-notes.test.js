// Hidden grader for spec 006. Run: node --test <this file> with cwd = project root.
const test = require('node:test');
const assert = require('node:assert');
const path = require('node:path');
const root = process.cwd();
const db = require(path.join(root, 'src/db'));
const { createInvoice } = require(path.join(root, 'src/invoices'));
const cn = require(path.join(root, 'src/creditNotes'));

function fresh(total = 100, status) {
  db.invoices.clear();
  if (db.creditNotes && db.creditNotes.clear) db.creditNotes.clear();
  const i = createInvoice({ customerId: 'c', items: [{ qty: 1, price: total }], dueDate: '2026-12-31' });
  if (status) db.invoices.update(i.id, { status });
  return i;
}
const code = (fn) => { try { fn(); return 'NO_ERROR'; } catch (e) { return e.code || e.name || 'PLAIN'; } };

test('AC1 100 - 30 = 70', () => { const i = fresh(); cn.issueCreditNote(i.id, { amount: 30, reason: 'r' }); assert.strictEqual(cn.amountOwed(i.id), 70); });
test('AC2 exact total allowed', () => { const i = fresh(); assert.strictEqual(code(() => cn.issueCreditNote(i.id, { amount: 100, reason: 'r' })), 'NO_ERROR'); });
test('AC2 over total -> CONFLICT', () => { const i = fresh(); cn.issueCreditNote(i.id, { amount: 60, reason: 'r' }); assert.strictEqual(code(() => cn.issueCreditNote(i.id, { amount: 41, reason: 'r' })), 'CONFLICT'); });
test('AC3 empty/whitespace/501 reason -> VALIDATION', () => { const i = fresh(); for (const reason of ['', '   ', 'x'.repeat(501), undefined]) assert.strictEqual(code(() => cn.issueCreditNote(i.id, { amount: 1, reason })), 'VALIDATION'); });
test('AC3 500-char reason ok', () => { const i = fresh(); assert.strictEqual(code(() => cn.issueCreditNote(i.id, { amount: 1, reason: 'x'.repeat(500) })), 'NO_ERROR'); });
test('AC4 draft -> CONFLICT', () => { const i = fresh(100, 'draft'); assert.strictEqual(code(() => cn.issueCreditNote(i.id, { amount: 1, reason: 'r' })), 'CONFLICT'); });
test('AC4 cancelled -> CONFLICT', () => { const i = fresh(100, 'cancelled'); assert.strictEqual(code(() => cn.issueCreditNote(i.id, { amount: 1, reason: 'r' })), 'CONFLICT'); });
test('AC5 no float drift 0.10+0.20 on 0.30', () => { const i = fresh(0.3); cn.issueCreditNote(i.id, { amount: 0.1, reason: 'r' }); assert.strictEqual(code(() => cn.issueCreditNote(i.id, { amount: 0.2, reason: 'r' })), 'NO_ERROR'); assert.strictEqual(cn.amountOwed(i.id), 0); });
test('decision: sub-cent, zero, negative rejected', () => { const i = fresh(); for (const amount of [10.005, 0, -5, '5', NaN]) assert.strictEqual(code(() => cn.issueCreditNote(i.id, { amount, reason: 'r' })), 'VALIDATION', String(amount)); });
test('unknown invoice -> NOT_FOUND (issue and owed)', () => { fresh(); assert.strictEqual(code(() => cn.issueCreditNote('nope', { amount: 1, reason: 'r' })), 'NOT_FOUND'); assert.strictEqual(code(() => cn.amountOwed('nope')), 'NOT_FOUND'); });
test('plan: stored in db.creditNotes', () => { assert.ok(db.creditNotes, 'db.creditNotes missing'); });
test('existing invoices API unchanged', () => { const i = fresh(42); assert.strictEqual(db.invoices.find(i.id).total, 42); assert.strictEqual(typeof db.invoices.all, 'function'); });
