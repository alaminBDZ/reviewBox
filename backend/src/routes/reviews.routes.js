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

// PUT /api/reviews/:id — Edit review/post
router.put('/:id', (req, res) => {
  const { body, stars, category, vendorName } = req.body;
  const updated = store.update(req.params.id, { body, stars, category, vendorName });
  if (!updated) return res.status(404).json({ error: 'Review not found' });
  res.json(updated);
});

// DELETE /api/reviews/:id — Delete review/post
router.delete('/:id', (req, res) => {
  const deleted = store.remove(req.params.id);
  if (!deleted) return res.status(404).json({ error: 'Review not found' });
  res.json({ message: 'Review deleted successfully', id: req.params.id });
});

// POST /api/reviews/:id/comments — Add comment
router.post('/:id/comments', (req, res) => {
  const { text, name } = req.body;
  if (!text) return res.status(400).json({ error: 'Comment text is required' });
  const comment = store.addComment(req.params.id, { text, name });
  if (!comment) return res.status(404).json({ error: 'Review not found' });
  res.status(201).json(comment);
});

// PUT /api/reviews/:id/comments/:commentId — Edit comment
router.put('/:id/comments/:commentId', (req, res) => {
  const { text } = req.body;
  if (!text) return res.status(400).json({ error: 'Comment text is required' });
  const updated = store.updateComment(req.params.id, req.params.commentId, text);
  if (!updated) return res.status(404).json({ error: 'Comment or review not found' });
  res.json(updated);
});

// DELETE /api/reviews/:id/comments/:commentId — Delete comment
router.delete('/:id/comments/:commentId', (req, res) => {
  const deleted = store.removeComment(req.params.id, req.params.commentId);
  if (!deleted) return res.status(404).json({ error: 'Comment or review not found' });
  res.json({ message: 'Comment deleted successfully', id: req.params.commentId });
});

module.exports = router;
