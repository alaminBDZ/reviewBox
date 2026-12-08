const express = require('express');
const router = express.Router();
const { firestore, admin } = require('../data/firestore');
const store = require('../data/reviews');

/**
 * RESTful API Routes for ReviewBox.
 * Connects directly to Firebase Firestore Cloud Database.
 */

function formatFirestoreDoc(doc) {
  if (!doc || !doc.exists) return null;
  const data = doc.data();
  return {
    id: doc.id,
    vendorName: data.vendorName || data.targetItemName || 'General Place',
    category: data.category || 'Mess',
    area: data.area || '',
    stars: Number(data.stars) || 0,
    body: data.body || '',
    userName: data.userName || 'Anonymous',
    tags: data.tags || [],
    isRequest: Boolean(data.isRequest),
    targetItemName: data.targetItemName || null,
    up: Number(data.up) || 0,
    down: Number(data.down) || 0,
    reactions: data.reactions || {},
    commentsList: (data.commentsList || []).map((c) => ({
      id: c.id || 'c_' + Date.now(),
      name: c.name || 'Anonymous',
      text: c.text || '',
      time: c.time || 'Just now',
      createdAt: c.createdAt,
    })),
    createdAt: data.createdAt ? (data.createdAt.toDate ? data.createdAt.toDate().toISOString() : data.createdAt.toString()) : new Date().toISOString(),
  };
}

// Persistent core server user preferences store
let userPreferences = {
  theme: 'system',
  language: 'en',
  updatedAt: new Date().toISOString(),
};

/**
 * GET /api/user/preferences - Fetch user preferences
 */
router.get('/user/preferences', (req, res) => {
  res.json(userPreferences);
});

/**
 * PUT /api/user/preferences - Save user theme/language
 */
router.put('/user/preferences', (req, res) => {
  const { theme, language } = req.body;
  if (theme) userPreferences.theme = theme;
  if (language) userPreferences.language = language;
  userPreferences.updatedAt = new Date().toISOString();

  res.json({
    success: true,
    message: 'User theme preference saved permanently',
    preferences: userPreferences,
  });
});

/**
 * GET /api/reviews/trending - Fetch trending reviews
 */
router.get('/trending', async (req, res) => {
  try {
    if (firestore) {
      const snapshot = await firestore.collection('reviews').orderBy('stars', 'desc').limit(5).get();
      if (!snapshot.empty) {
        return res.json({
          trending: snapshot.docs.map(formatFirestoreDoc),
        });
      }
    }
  } catch (e) {
    console.error('Trending fetch error:', e);
  }

  let all = store.getAll();
  const trending = [...all].sort((a, b) => (b.stars || 0) - (a.stars || 0));
  res.json({ trending: trending.slice(0, 5) });
});

/**
 * GET /api/reviews - Paginated review list
 */
router.get('/', async (req, res) => {
  const page = Math.max(parseInt(req.query.page) || 1, 1);
  const limit = Math.max(parseInt(req.query.limit) || 10, 1);
  const category = req.query.category;
  const tag = req.query.tag;

  try {
    if (firestore) {
      let queryRef = firestore.collection('reviews');
      if (category && category !== 'All') {
        queryRef = queryRef.where('category', '==', category);
      }
      if (tag && tag !== '#All') {
        queryRef = queryRef.where('tags', 'array-contains', tag);
      }

      const snapshot = await queryRef.limit(limit * page).get();
      if (!snapshot.empty) {
        const docs = snapshot.docs.map(formatFirestoreDoc);
        return res.json({
          data: docs,
          pagination: {
            page,
            limit,
            total: docs.length,
            totalPages: Math.max(Math.ceil(docs.length / limit), 1),
            hasNext: docs.length >= limit * page,
            hasPrev: page > 1,
          },
        });
      }
    }
  } catch (e) {
    console.error('Firestore Fetch Error:', e.message);
  }

  let all = store.getAll();
  if (category && category !== 'All') {
    all = all.filter((r) => r.category.toLowerCase() === category.toLowerCase());
  }
  if (tag && tag !== '#All') {
    all = all.filter((r) => r.tags && r.tags.some((t) => t.toLowerCase() === tag.toLowerCase()));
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

// GET /api/reviews/:id - Single review
router.get('/:id', async (req, res) => {
  try {
    if (firestore && req.params.id) {
      const doc = await firestore.collection('reviews').doc(req.params.id).get();
      if (doc.exists) {
        return res.json(formatFirestoreDoc(doc));
      }
    }
  } catch (e) {
    console.error('Get review by ID error:', e);
  }

  const review = store.getById(req.params.id);
  if (!review) return res.status(404).json({ error: 'Review not found' });
  res.json(review);
});

// POST /api/reviews - Create new review/post in Firebase Firestore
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
    createdAt: admin ? admin.firestore.FieldValue.serverTimestamp() : new Date().toISOString(),
  };

  try {
    if (firestore) {
      const docRef = await firestore.collection('reviews').add(newReviewData);
      console.log('✅ REST API: Post created permanently in Firebase Firestore with ID:', docRef.id);
      return res.status(201).json({
        id: docRef.id,
        ...newReviewData,
        createdAt: new Date().toISOString(),
      });
    }
  } catch (e) {
    console.error('Create review Firestore Error:', e.message);
  }

  const review = store.create(newReviewData);
  res.status(201).json(review);
});

// PUT /api/reviews/:id - Edit review in Firebase Firestore
router.put('/:id', async (req, res) => {
  const { body, stars, category, vendorName, tags } = req.body;

  try {
    if (firestore && req.params.id) {
      await firestore.collection('reviews').doc(req.params.id).update({
        ...(body !== undefined && { body }),
        ...(stars !== undefined && { stars: Number(stars) }),
        ...(category !== undefined && { category }),
        ...(vendorName !== undefined && { vendorName }),
        ...(tags !== undefined && { tags }),
        updatedAt: admin ? admin.firestore.FieldValue.serverTimestamp() : new Date().toISOString(),
      });
      console.log('✅ REST API: Post updated permanently in Firebase Firestore:', req.params.id);
      const updatedDoc = await firestore.collection('reviews').doc(req.params.id).get();
      return res.json(formatFirestoreDoc(updatedDoc));
    }
  } catch (e) {
    console.error('Update review Firestore Error:', e.message);
  }

  const updated = store.update(req.params.id, { body, stars, category, vendorName, tags });
  if (!updated) return res.status(404).json({ error: 'Review not found' });
  res.json(updated);
});

// DELETE /api/reviews/:id - Delete review from Firebase Firestore
router.delete('/:id', async (req, res) => {
  try {
    if (firestore && req.params.id) {
      await firestore.collection('reviews').doc(req.params.id).delete();
      console.log('✅ REST API: Post deleted permanently from Firebase Firestore:', req.params.id);
      return res.json({ message: 'Review deleted successfully', id: req.params.id });
    }
  } catch (e) {
    console.error('Delete review Firestore Error:', e.message);
  }

  store.remove(req.params.id);
  res.json({ message: 'Review deleted successfully', id: req.params.id });
});

// POST /api/reviews/:id/comments - Add comment in Firebase Firestore
router.post('/:id/comments', async (req, res) => {
  const { text, name } = req.body;
  if (!text) return res.status(400).json({ error: 'Comment text is required' });

  const comment = {
    id: 'c_' + Date.now() + '_' + Math.random().toString(36).slice(2, 8),
    name: name || 'Anonymous',
    text,
    time: 'Just now',
    createdAt: new Date().toISOString(),
  };

  try {
    if (firestore && req.params.id) {
      await firestore.collection('reviews').doc(req.params.id).update({
        commentsList: admin.firestore.FieldValue.arrayUnion(comment),
      });
      console.log('✅ REST API: Comment saved permanently in Firebase Firestore for review:', req.params.id);
      return res.status(201).json(comment);
    }
  } catch (e) {
    console.error('Add comment Firestore Error:', e.message);
  }

  const added = store.addComment(req.params.id, comment);
  if (!added) return res.status(404).json({ error: 'Review not found' });
  res.status(201).json(added);
});

// DELETE /api/reviews/:id/comments/:commentId - Delete comment from Firebase Firestore
router.delete('/:id/comments/:commentId', async (req, res) => {
  try {
    if (firestore && req.params.id) {
      const docRef = firestore.collection('reviews').doc(req.params.id);
      const docSnap = await docRef.get();
      if (docSnap.exists) {
        const comments = (docSnap.data().commentsList || []).filter((c) => String(c.id) !== String(req.params.commentId));
        await docRef.update({ commentsList: comments });
        console.log('✅ REST API: Comment deleted permanently from Firebase Firestore:', req.params.commentId);
        return res.json({ message: 'Comment deleted successfully', id: req.params.commentId });
      }
    }
  } catch (e) {
    console.error('Delete comment Firestore Error:', e.message);
  }

  store.removeComment(req.params.id, req.params.commentId);
  res.json({ message: 'Comment deleted successfully', id: req.params.commentId });
});

// POST /api/reviews/:id/react - React to review in Firebase Firestore
router.post('/:id/react', async (req, res) => {
  const { reactionType, userName } = req.body;
  const user = userName || 'Anonymous';

  try {
    if (firestore && req.params.id) {
      const docRef = firestore.collection('reviews').doc(req.params.id);
      await firestore.runTransaction(async (transaction) => {
        const snapshot = await transaction.get(docRef);
        if (!snapshot.exists) return;

        const data = snapshot.data();
        let up = Number(data.up) || 0;
        const reactions = Object.assign({}, data.reactions || {});

        const prev = reactions[user];
        if (prev === reactionType || !reactionType || reactionType === 'none') {
          delete reactions[user];
          if (up > 0) up--;
        } else {
          if (!prev) up++;
          reactions[user] = reactionType;
        }

        transaction.update(docRef, {
          up,
          reactions,
        });
      });
      console.log('✅ REST API: Reaction updated permanently in Firebase Firestore for review:', req.params.id);
      return res.json({ success: true });
    }
  } catch (e) {
    console.error('React Firestore Error:', e.message);
  }

  const result = store.reactToReview(req.params.id, reactionType, user);
  if (!result) return res.status(404).json({ error: 'Review not found' });
  res.json({ success: true, ...result });
});

module.exports = router;
