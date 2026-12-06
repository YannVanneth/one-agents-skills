const test = require('node:test'); const assert = require('node:assert');
const db = require('../src/db'); const r = require('../src/reports');
test('counts by status', () => { db.invoices.clear(); db.invoices.insert({ status: 'paid', total: 1, dueDate: '2026-01-01' }); assert.deepStrictEqual(r.countByStatus(), { paid: 1 }); });
