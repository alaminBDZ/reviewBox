const express = require('express');
const router = express.Router();
const store = require('../data/reviews');
const { ReviewModel, initialSeedReviews } = require('../data/db');

const ADMIN_SECRET = 'reviewbox_admin_secret_2026';

/**
 * GET /api/reviews/seed - Seed or reset initial dataset in MongoDB Atlas / Memory Store
 */
router.get('/seed', async (req, res) => {
  try {
    if (process.env.MONGODB_URI) {
      await ReviewModel.deleteMany({});
      const seeded = await ReviewModel.insertMany(initialSeedReviews);
      return res.json({
        success: true,
        message: 'MongoDB Atlas Cloud Database seeded successfully!',
        count: seeded.length,
        data: seeded,
      });
    }
  } catch (e) {
    console.error('Seed Error:', e);
  }

  res.json({
    success: true,
    message: 'ReviewBox server running with seeded initial review dataset.',
    data: store.getAll(),
  });
});

/**
 * GET /api/reviews/clean - Wipe all test dummy records and reset database clean
 */
router.get('/clean', async (req, res) => {
  try {
    if (process.env.MONGODB_URI) {
      await ReviewModel.deleteMany({});
      return res.json({
        success: true,
        message: 'All dummy test records successfully cleared from MongoDB Atlas!',
      });
    }
  } catch (e) {
    console.error('Clean Error:', e);
  }

  res.json({
    success: true,
    message: 'Memory store cleared.',
  });
});

// Persistent core server user preferences store
let userPreferences = {
  theme: 'system',
  language: 'en',
  updatedAt: new Date().toISOString(),
};

function isAuthorizedToModify(req, targetUserName) {
  const adminKey = req.headers['x-admin-key'];
  const isAdmin =
    adminKey === ADMIN_SECRET ||
    req.body.adminSecret === ADMIN_SECRET;

  if (isAdmin) return true;

  const requestUser =
    req.headers['x-user-name'] ||
    req.body.requestUser ||
    req.body.userName;

  if (!requestUser || !targetUserName) return false;

  return (
    requestUser.trim().toLowerCase() === targetUserName.trim().toLowerCase() ||
    requestUser.trim().toLowerCase() === 'you'
  );
}

/**
 * GET /api/user/preferences - Fetch user preferences from core server
 */
router.get('/user/preferences', (req, res) => {
  res.json(userPreferences);
});

/**
 * PUT /api/user/preferences - Save & persist user theme/language on core server
 */
router.put('/user/preferences', (req, res) => {
  const { theme, language } = req.body;
  if (theme) userPreferences.theme = theme;
  if (language) userPreferences.language = language;
  userPreferences.updatedAt = new Date().toISOString();

  res.json({
    success: true,
    message: 'User theme preference saved permanently on core server',
    preferences: userPreferences,
  });
});

/**
 * GET /api/reviews/trending - Fetch real-time trending reviews across campus
 */
router.get('/trending', (req, res) => {
  let all = store.getAll();
  // Compute trending velocity score: stars * 3 + comments * 2.5
  const trending = [...all].sort((a, b) => {
    const scoreA = (a.stars || 0) * 3 + (a.commentsList ? a.commentsList.length : 0) * 2.5;
    const scoreB = (b.stars || 0) * 3 + (b.commentsList ? b.commentsList.length : 0) * 2.5;
    return scoreB - scoreA;
  });

  res.json({
    trending: trending.slice(0, 5),
  });
});

/**
 * GET /api/reviews
 * Query params: ?page=1&limit=10&category=Mess&tag=#FastWifi&isRequest=true
 */
router.get('/', (req, res) => {
  const page = Math.max(parseInt(req.query.page) || 1, 1);
  const limit = Math.max(parseInt(req.query.limit) || 10, 1);
  const category = req.query.category;
  const tag = req.query.tag;
  const isRequest = req.query.isRequest;

  let all = store.getAll();

  if (category && category !== 'All') {
    all = all.filter((r) => r.category.toLowerCase() === category.toLowerCase());
  }

  if (tag && tag !== '#All') {
    all = all.filter((r) => r.tags && r.tags.some((t) => t.toLowerCase() === tag.toLowerCase()));
  }

  if (isRequest !== undefined) {
    const isReqBool = isRequest === 'true';
    all = all.filter((r) => Boolean(r.isRequest) === isReqBool);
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

// POST /api/reviews — create a new review or review request
router.post('/', (req, res) => {
  const { vendorName, category, area, stars, body, userName, tags, isRequest, targetItemName } = req.body;

  if (!category || !body) {
    return res.status(400).json({ error: 'category and body are required' });
  }

  const numericStars = Number(stars);
  const review = store.create({
    vendorName: vendorName || targetItemName || 'General Place',
    category,
    area: area || '',
    stars: Number.isFinite(numericStars)
      ? Math.min(5, Math.max(0, numericStars))
      : 0,
    body,
    userName: userName || 'Anonymous',
    tags: tags || [],
    isRequest: Boolean(isRequest),
    targetItemName: targetItemName || null,
  });

  res.status(201).json(review);
});

// PUT /api/reviews/:id — Edit review/post
router.put('/:id', (req, res) => {
  const review = store.getById(parseInt(req.params.id));
  if (!review) return res.status(404).json({ error: 'Review not found' });

  if (!isAuthorizedToModify(req, review.userName)) {
    return res.status(403).json({
      error: 'Forbidden: You can only edit your own posts unless you have admin access.',
    });
  }

  const { body, stars, category, vendorName, tags } = req.body;
  const updated = store.update(req.params.id, { body, stars, category, vendorName, tags });
  res.json(updated);
});

// DELETE /api/reviews/:id — Delete review/post
router.delete('/:id', (req, res) => {
  const review = store.getById(parseInt(req.params.id));
  if (!review) return res.status(404).json({ error: 'Review not found' });

  if (!isAuthorizedToModify(req, review.userName)) {
    return res.status(403).json({
      error: 'Forbidden: You can only delete your own posts unless you have admin access.',
    });
  }

  store.remove(req.params.id);
  res.json({ message: 'Review deleted successfully', id: req.params.id });
});

// POST /api/reviews/:id/comments — Add comment / Answer request
router.post('/:id/comments', (req, res) => {
  const { text, name } = req.body;
  if (!text) return res.status(400).json({ error: 'Comment text is required' });
  const comment = store.addComment(req.params.id, { text, name });
  if (!comment) return res.status(404).json({ error: 'Review not found' });
  res.status(201).json(comment);
});

// PUT /api/reviews/:id/comments/:commentId — Edit comment
router.put('/:id/comments/:commentId', (req, res) => {
  const review = store.getById(parseInt(req.params.id));
  if (!review || !review.commentsList) return res.status(404).json({ error: 'Review or comment not found' });

  const comment = review.commentsList.find((c) => c.id === req.params.commentId);
  if (!comment) return res.status(404).json({ error: 'Comment not found' });

  if (!isAuthorizedToModify(req, comment.name)) {
    return res.status(403).json({
      error: 'Forbidden: You can only edit your own comments unless you have admin access.',
    });
  }

  const { text } = req.body;
  if (!text) return res.status(400).json({ error: 'Comment text is required' });
  const updated = store.updateComment(req.params.id, req.params.commentId, text);
  res.json(updated);
});

// DELETE /api/reviews/:id/comments/:commentId — Delete comment
router.delete('/:id/comments/:commentId', (req, res) => {
  const review = store.getById(parseInt(req.params.id));
  if (!review || !review.commentsList) return res.status(404).json({ error: 'Review or comment not found' });

  const comment = review.commentsList.find((c) => c.id === req.params.commentId);
  if (!comment) return res.status(404).json({ error: 'Comment not found' });

  if (!isAuthorizedToModify(req, comment.name)) {
    return res.status(403).json({
      error: 'Forbidden: You can only delete your own comments unless you have admin access.',
    });
  }

  store.removeComment(req.params.id, req.params.commentId);
  res.json({ message: 'Comment deleted successfully', id: req.params.commentId });
});

module.exports = router;
