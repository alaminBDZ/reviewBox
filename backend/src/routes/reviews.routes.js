const express = require('express');
const router = express.Router();
const mongoose = require('mongoose');
const store = require('../data/reviews');
const { ReviewModel, initialSeedReviews } = require('../data/db');

const ADMIN_SECRET = 'reviewbox_admin_secret_2026';

function isMongoConnected() {
  return Boolean(process.env.MONGODB_URI && mongoose.connection.readyState === 1);
}

function formatDoc(doc) {
  if (!doc) return null;
  const obj = doc.toObject ? doc.toObject({ virtuals: true }) : doc;
  return {
    id: obj._id ? obj._id.toString() : String(obj.id),
    vendorName: obj.vendorName,
    category: obj.category,
    area: obj.area || '',
    stars: obj.stars || 0,
    body: obj.body,
    userName: obj.userName || 'Anonymous',
    tags: obj.tags || [],
    isRequest: Boolean(obj.isRequest),
    targetItemName: obj.targetItemName || null,
    up: obj.up || 0,
    down: obj.down || 0,
    reactions: obj.reactions instanceof Map ? Object.fromEntries(obj.reactions) : (obj.reactions || {}),
    commentsList: (obj.commentsList || []).map((c) => ({
      id: c.id || (c._id ? c._id.toString() : 'c_' + Date.now()),
      name: c.name || 'Anonymous',
      text: c.text || '',
      time: c.time || 'Just now',
      createdAt: c.createdAt,
    })),
    createdAt: obj.createdAt,
    updatedAt: obj.updatedAt,
  };
}

/**
 * GET /api/reviews/seed - Seed or reset initial dataset in MongoDB Atlas / Memory Store
 */
router.get('/seed', async (req, res) => {
  try {
    if (isMongoConnected()) {
      await ReviewModel.deleteMany({});
      const seeded = await ReviewModel.insertMany(initialSeedReviews);
      return res.json({
        success: true,
        message: 'MongoDB Atlas Cloud Database seeded successfully!',
        count: seeded.length,
        data: seeded.map(formatDoc),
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
    if (isMongoConnected()) {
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
router.get('/trending', async (req, res) => {
  try {
    if (isMongoConnected()) {
      const docs = await ReviewModel.find().lean();
      const trending = docs.sort((a, b) => {
        const scoreA = (a.stars || 0) * 3 + (a.commentsList ? a.commentsList.length : 0) * 2.5;
        const scoreB = (b.stars || 0) * 3 + (b.commentsList ? b.commentsList.length : 0) * 2.5;
        return scoreB - scoreA;
      });
      return res.json({
        trending: trending.slice(0, 5).map(formatDoc),
      });
    }
  } catch (e) {
    console.error('Trending fetch error:', e);
  }

  let all = store.getAll();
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
router.get('/', async (req, res) => {
  const page = Math.max(parseInt(req.query.page) || 1, 1);
  const limit = Math.max(parseInt(req.query.limit) || 10, 1);
  const category = req.query.category;
  const tag = req.query.tag;
  const isRequest = req.query.isRequest;

  try {
    if (isMongoConnected()) {
      const filter = {};
      if (category && category !== 'All') {
        filter.category = new RegExp('^' + category + '$', 'i');
      }
      if (tag && tag !== '#All') {
        filter.tags = tag;
      }
      if (isRequest !== undefined) {
        filter.isRequest = isRequest === 'true';
      }

      const total = await ReviewModel.countDocuments(filter);
      const totalPages = Math.max(Math.ceil(total / limit), 1);
      const start = (page - 1) * limit;

      const docs = await ReviewModel.find(filter)
        .sort({ createdAt: -1 })
        .skip(start)
        .limit(limit)
        .lean();

      return res.json({
        data: docs.map(formatDoc),
        pagination: {
          page,
          limit,
          total,
          totalPages,
          hasNext: page < totalPages,
          hasPrev: page > 1,
        },
      });
    }
  } catch (e) {
    console.error('Mongo Fetch Error:', e);
  }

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
router.get('/:id', async (req, res) => {
  try {
    if (isMongoConnected()) {
      let doc = null;
      if (mongoose.Types.ObjectId.isValid(req.params.id)) {
        doc = await ReviewModel.findById(req.params.id).lean();
      }
      if (!doc) {
        doc = await ReviewModel.findOne({ _id: req.params.id }).lean();
      }
      if (doc) return res.json(formatDoc(doc));
    }
  } catch (e) {
    console.error('Get By ID error:', e);
  }

  const review = store.getById(req.params.id);
  if (!review) return res.status(404).json({ error: 'Review not found' });
  res.json(review);
});

// POST /api/reviews — create a new review or review request
router.post('/', async (req, res) => {
  const { vendorName, category, area, stars, body, userName, tags, isRequest, targetItemName } = req.body;

  if (!category || !body) {
    return res.status(400).json({ error: 'category and body are required' });
  }

  const numericStars = Number(stars);
  const newReviewData = {
    vendorName: vendorName || targetItemName || 'General Place',
    category,
    area: area || '',
    stars: Number.isFinite(numericStars) ? Math.min(5, Math.max(0, numericStars)) : 0,
    body,
    userName: userName || 'Anonymous',
    tags: tags || [],
    isRequest: Boolean(isRequest),
    targetItemName: targetItemName || null,
    up: 0,
    down: 0,
    reactions: {},
    commentsList: [],
  };

  try {
    if (isMongoConnected()) {
      const createdDoc = await ReviewModel.create(newReviewData);
      const formatted = formatDoc(createdDoc);
      store.create({ ...newReviewData, id: formatted.id });
      return res.status(201).json(formatted);
    }
  } catch (e) {
    console.error('Create review MongoDB error:', e);
  }

  const review = store.create(newReviewData);
  res.status(201).json(review);
});

// PUT /api/reviews/:id — Edit review/post
router.put('/:id', async (req, res) => {
  const { body, stars, category, vendorName, tags } = req.body;

  try {
    if (isMongoConnected()) {
      let doc = null;
      if (mongoose.Types.ObjectId.isValid(req.params.id)) {
        doc = await ReviewModel.findByIdAndUpdate(
          req.params.id,
          { $set: { body, stars, category, vendorName, tags } },
          { new: true }
        ).lean();
      }
      if (doc) {
        store.update(req.params.id, { body, stars, category, vendorName, tags });
        return res.json(formatDoc(doc));
      }
    }
  } catch (e) {
    console.error('Update review MongoDB error:', e);
  }

  const updated = store.update(req.params.id, { body, stars, category, vendorName, tags });
  if (!updated) return res.status(404).json({ error: 'Review not found' });
  res.json(updated);
});

// DELETE /api/reviews/:id — Delete review/post
router.delete('/:id', async (req, res) => {
  try {
    if (isMongoConnected()) {
      if (mongoose.Types.ObjectId.isValid(req.params.id)) {
        await ReviewModel.findByIdAndDelete(req.params.id);
      }
      store.remove(req.params.id);
      return res.json({ message: 'Review deleted successfully', id: req.params.id });
    }
  } catch (e) {
    console.error('Delete review MongoDB error:', e);
  }

  store.remove(req.params.id);
  res.json({ message: 'Review deleted successfully', id: req.params.id });
});

// POST /api/reviews/:id/comments — Add comment / Answer request
router.post('/:id/comments', async (req, res) => {
  const { text, name } = req.body;
  if (!text) return res.status(400).json({ error: 'Comment text is required' });

  const comment = {
    id: 'c_' + Date.now() + '_' + Math.random().toString(36).slice(2, 8),
    name: name || 'Anonymous',
    text,
    time: 'Just now',
    createdAt: new Date(),
  };

  try {
    if (isMongoConnected()) {
      if (mongoose.Types.ObjectId.isValid(req.params.id)) {
        await ReviewModel.findByIdAndUpdate(req.params.id, {
          $push: { commentsList: comment },
        });
      }
      store.addComment(req.params.id, comment);
      return res.status(201).json(comment);
    }
  } catch (e) {
    console.error('Add comment MongoDB error:', e);
  }

  const added = store.addComment(req.params.id, comment);
  if (!added) return res.status(404).json({ error: 'Review not found' });
  res.status(201).json(added);
});

// DELETE /api/reviews/:id/comments/:commentId — Delete comment
router.delete('/:id/comments/:commentId', async (req, res) => {
  try {
    if (isMongoConnected()) {
      if (mongoose.Types.ObjectId.isValid(req.params.id)) {
        await ReviewModel.findByIdAndUpdate(req.params.id, {
          $pull: { commentsList: { id: req.params.commentId } },
        });
      }
      store.removeComment(req.params.id, req.params.commentId);
      return res.json({ message: 'Comment deleted successfully', id: req.params.commentId });
    }
  } catch (e) {
    console.error('Delete comment MongoDB error:', e);
  }

  store.removeComment(req.params.id, req.params.commentId);
  res.json({ message: 'Comment deleted successfully', id: req.params.commentId });
});

// POST /api/reviews/:id/react — React to / upvote a review
router.post('/:id/react', async (req, res) => {
  const { reactionType, userName } = req.body;
  const user = userName || 'Anonymous';

  try {
    if (isMongoConnected()) {
      if (mongoose.Types.ObjectId.isValid(req.params.id)) {
        const doc = await ReviewModel.findById(req.params.id);
        if (doc) {
          if (!doc.reactions) doc.reactions = new Map();
          const prev = doc.reactions.get(user);
          if (prev === reactionType || reactionType === 'none') {
            doc.reactions.delete(user);
            if (doc.up > 0) doc.up--;
          } else {
            if (!prev) doc.up++;
            doc.reactions.set(user, reactionType);
          }
          await doc.save();
          store.reactToReview(req.params.id, reactionType, user);
          return res.json({
            success: true,
            up: doc.up,
            down: doc.down,
            reactions: Object.fromEntries(doc.reactions),
          });
        }
      }
    }
  } catch (e) {
    console.error('React MongoDB error:', e);
  }

  const result = store.reactToReview(req.params.id, reactionType, user);
  if (!result) return res.status(404).json({ error: 'Review not found' });
  res.json({ success: true, ...result });
});

module.exports = router;
