const express = require('express');
const db = require('./db');
const router = express.Router();
router.post('/', async (req, res) => {
  const { customerId, items, dueDate } = req.body;
  const total = items.reduce((s, i) => s + i.qty * i.price, 0);
  const inv = await db.invoices.insert({ customerId, items, total, dueDate, status: 'draft' });
  res.status(201).json(inv);
});
router.get('/:id', async (req, res) => res.json(await db.invoices.find(req.params.id)));
module.exports = router;
