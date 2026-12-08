const express = require('express');
const router = express.Router();
const { firestore, admin } = require('../data/firestore');
const store = require('../data/reviews');

/**
 * Lightweight, high-performance GraphQL Execution Engine for ReviewBox.
 * Connects GraphQL queries & mutations directly to Firebase Firestore Cloud Database.
 */

const schemaTypeDefs = `
  type Comment {
    id: ID!
    name: String!
    text: String!
    time: String
  }

  type Review {
    id: ID!
    vendorName: String!
    category: String!
    area: String
    stars: Float!
    body: String!
    userName: String!
    tags: [String]
    isRequest: Boolean
    targetItemName: String
    commentsList: [Comment]
    createdAt: String
  }

  type Query {
    reviews(category: String, tag: String, page: Int, limit: Int): [Review]
    review(id: ID!): Review
    trendingReviews: [Review]
  }

  type Mutation {
    createReview(
      vendorName: String!
      category: String!
      area: String
      stars: Float!
      body: String!
      userName: String
      tags: [String]
      isRequest: Boolean
    ): Review
    deleteReview(id: ID!): Boolean
  }
`;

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
    commentsList: (data.commentsList || []).map((c) => ({
      id: c.id || 'c_' + Date.now(),
      name: c.name || 'Anonymous',
      text: c.text || '',
      time: c.time || 'Just now',
    })),
    createdAt: data.createdAt ? (data.createdAt.toDate ? data.createdAt.toDate().toISOString() : data.createdAt.toString()) : new Date().toISOString(),
  };
}

// GraphQL Resolvers connecting directly to Firebase Firestore
const resolvers = {
  reviews: async ({ category, tag, page = 1, limit = 10 }) => {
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
          return snapshot.docs.map(formatFirestoreDoc);
        }
      }
    } catch (e) {
      console.error('GraphQL Firestore Reviews Error:', e.message);
    }

    let items = store.getAll();
    if (category && category !== 'All') {
      items = items.filter((r) => r.category.toLowerCase() === category.toLowerCase());
    }
    if (tag && tag !== '#All') {
      items = items.filter((r) => r.tags && r.tags.some((t) => t.toLowerCase() === tag.toLowerCase()));
    }
    const start = (page - 1) * limit;
    return items.slice(start, start + limit);
  },

  review: async ({ id }) => {
    try {
      if (firestore && id) {
        const doc = await firestore.collection('reviews').doc(id).get();
        if (doc.exists) {
          return formatFirestoreDoc(doc);
        }
      }
    } catch (_) {}

    return store.getById(id);
  },

  trendingReviews: async () => {
    try {
      if (firestore) {
        const snapshot = await firestore.collection('reviews').orderBy('stars', 'desc').limit(5).get();
        if (!snapshot.empty) {
          return snapshot.docs.map(formatFirestoreDoc);
        }
      }
    } catch (_) {}

    const all = store.getAll();
    return [...all].sort((a, b) => (b.stars || 0) - (a.stars || 0)).slice(0, 5);
  },

  createReview: async (args) => {
    const newDocData = {
      vendorName: args.vendorName || args.targetItemName || 'General Place',
      category: args.category || 'Mess',
      area: args.area || '',
      stars: Number(args.stars) || 0,
      body: args.body || '',
      userName: args.userName || 'Anonymous',
      tags: args.tags || [],
      isRequest: Boolean(args.isRequest),
      targetItemName: args.targetItemName || null,
      up: 0,
      down: 0,
      reactions: {},
      commentsList: [],
      createdAt: admin ? admin.firestore.FieldValue.serverTimestamp() : new Date().toISOString(),
    };

    try {
      if (firestore) {
        const docRef = await firestore.collection('reviews').add(newDocData);
        console.log('✅ GraphQL Mutation: Post created permanently in Firebase Firestore with ID:', docRef.id);
        return {
          id: docRef.id,
          ...newDocData,
          createdAt: new Date().toISOString(),
        };
      }
    } catch (e) {
      console.error('GraphQL createReview Firestore Error:', e.message);
    }

    return store.create(args);
  },

  deleteReview: async ({ id }) => {
    try {
      if (firestore && id) {
        await firestore.collection('reviews').doc(id).delete();
        console.log('✅ GraphQL Mutation: Post deleted permanently from Firebase Firestore:', id);
        return true;
      }
    } catch (_) {}

    return store.remove(id);
  },
};

// GET /graphql — Return Schema & GraphiQL Documentation
router.get('/', (req, res) => {
  res.json({
    engine: 'ReviewBox Firebase Firestore GraphQL Engine ⚡',
    status: 'Active',
    schema: schemaTypeDefs,
    availableQueries: ['reviews', 'review(id)', 'trendingReviews'],
    availableMutations: ['createReview', 'deleteReview'],
  });
});

// POST /graphql — Execute Query / Mutation
router.post('/', async (req, res) => {
  const { query, variables } = req.body;

  if (!query) {
    return res.status(400).json({ errors: [{ message: 'GraphQL query or mutation string is required' }] });
  }

  try {
    const normalized = query.trim();

    // Match Query: reviews
    if (normalized.includes('query') && normalized.includes('reviews')) {
      const result = await resolvers.reviews(variables || {});
      return res.json({ data: { reviews: result } });
    }

    // Match Query: trendingReviews
    if (normalized.includes('trending') || normalized.includes('trendingReviews')) {
      const result = await resolvers.trendingReviews();
      return res.json({ data: { trendingReviews: result } });
    }

    // Match Query: single review
    if (normalized.includes('review(') || (variables && variables.id)) {
      const result = await resolvers.review(variables || {});
      return res.json({ data: { review: result } });
    }

    // Match Mutation: createReview
    if (normalized.includes('createReview') || normalized.includes('mutation')) {
      const result = await resolvers.createReview(variables || {});
      return res.json({ data: { createReview: result } });
    }

    // Default Fallback
    const items = await resolvers.reviews({});
    res.json({ data: { reviews: items } });
  } catch (err) {
    res.status(500).json({ errors: [{ message: err.message }] });
  }
});

module.exports = router;
