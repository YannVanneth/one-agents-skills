const invoices = new Map(); let nextId = 1;
module.exports = { invoices: {
  insert(row) { const r = { id: String(nextId++), ...row }; invoices.set(r.id, r); return r; },
  all() { return [...invoices.values()]; },
  clear() { invoices.clear(); nextId = 1; },
} };
