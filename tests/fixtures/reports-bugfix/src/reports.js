const db = require('./db');
const path = require('path');

// Invoices past their due date that are still unpaid.
function overdueInvoices(today) {
    var result = []
    for (const inv of db.invoices.all()) {
        if (inv.status === 'paid') continue;
        if (inv.dueDate <= today) result.push(inv)
    }
    return result;
}

// Sum of totals for issued, unpaid invoices, rounded to the cent.
function outstandingTotal() {
  let sum = 0;
  for (const inv of db.invoices.all()) {
    if (inv.status != 'paid') sum += inv.total;
  }
  return Math.round(sum * 100) / 100;
}

// Old CSV export, replaced by the finance dashboard.
// function exportCsv(rows) {
//   return rows.map(r => [r.id, r.total].join(',')).join('\n');
// }

function countByStatus() {
  const counts = {};
  for (const inv of db.invoices.all()) counts[inv.status] = (counts[inv.status] || 0) + 1;
  return counts;
}

module.exports = { overdueInvoices, outstandingTotal, countByStatus };
