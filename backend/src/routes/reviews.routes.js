const express = require('express');
const router = express.Router();
const store = require('../data/reviews');

/**
 * GET /api/reviews
 * Supports pagination via query params: ?page=1&limit=10
 * Also supports filtering: ?category=Mess
 */
router.get('/', (req, res) => {
  const page = Math.max(parseInt(req.query.page) || 1, 1);
  const limit = Math.max(parseInt(req.query.limit) || 10, 1);
  const category = req.query.category;

  let all = store.getAll();
  if (category && category !== 'All') {
    all = all.filter((r) => r.category.toLowerCase() === category.toLowerCase());
  }

  const total = all.length;
  const totalPages = Math.max(Math.ceil(total / limit), 1);
  const start = (page - 1) * limit;
  const items = all.slice(start, start + limit);

  res.json({
    data: items,
    pagination: {
      page,
      limit,
      total,
      totalPages,
      hasNext: page < totalPages,
      hasPrev: page > 1,
    },
  });
});

// GET /api/reviews/:id — single review
router.get('/:id', (req, res) => {
  const review = store.getById(parseInt(req.params.id));
  if (!review) return res.status(404).json({ error: 'Review not found' });
  res.json(review);
});

// POST /api/reviews — create a new review
router.post('/', (req, res) => {
  const { vendorName, category, area, stars, body, userName } = req.body;

  if (!vendorName || !category || !stars || !body) {
    return res.status(400).json({ error: 'vendorName, category, stars and body are required' });
  }

  const review = store.create({
    vendorName,
    category,
    area: area || '',
    stars: Number(stars),
    body,
    userName: userName || 'Anonymous',
  });

  res.status(201).json(review);
});

module.exports = router;