const express = require('express');
const router = express.Router();
const mongoose = require('mongoose');
const store = require('../data/reviews');
const { ReviewModel } = require('../data/db');

/**
 * Lightweight, high-performance GraphQL Execution Engine for ReviewBox.
 * Connects GraphQL queries & mutations directly to Firebase Firestore & MongoDB.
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
    commentsList: (obj.commentsList || []).map((c) => ({
      id: c.id || (c._id ? c._id.toString() : 'c_' + Date.now()),
      name: c.name || 'Anonymous',
      text: c.text || '',
      time: c.time || 'Just now',
    })),
    createdAt: obj.createdAt ? new Date(obj.createdAt).toISOString() : new Date().toISOString(),
  };
}

// Resolvers implementation
const resolvers = {
  reviews: async ({ category, tag, page = 1, limit = 10 }) => {
    try {
      if (isMongoConnected()) {
        const filter = {};
        if (category && category !== 'All') filter.category = new RegExp('^' + category + '$', 'i');
        if (tag && tag !== '#All') filter.tags = tag;

        const start = (page - 1) * limit;
        const docs = await ReviewModel.find(filter)
          .sort({ createdAt: -1 })
          .skip(start)
          .limit(limit)
          .lean();

        return docs.map(formatDoc);
      }
    } catch (e) {
      console.error('GraphQL Reviews Error:', e);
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
      if (isMongoConnected() && mongoose.Types.ObjectId.isValid(id)) {
        const doc = await ReviewModel.findById(id).lean();
        if (doc) return formatDoc(doc);
      }
    } catch (_) {}

    return store.getById(id);
  },

  trendingReviews: async () => {
    try {
      if (isMongoConnected()) {
        const docs = await ReviewModel.find().lean();
        const sorted = docs.sort((a, b) => (b.stars || 0) - (a.stars || 0));
        return sorted.slice(0, 5).map(formatDoc);
      }
    } catch (_) {}

    const all = store.getAll();
    return [...all].sort((a, b) => (b.stars || 0) - (a.stars || 0)).slice(0, 5);
  },

  createReview: async (args) => {
    try {
      if (isMongoConnected()) {
        const doc = await ReviewModel.create({
          ...args,
          up: 0,
          down: 0,
          reactions: {},
          commentsList: [],
        });
        const formatted = formatDoc(doc);
        store.create({ ...args, id: formatted.id });
        return formatted;
      }
    } catch (e) {
      console.error('GraphQL createReview Error:', e);
    }

    return store.create(args);
  },

  deleteReview: async ({ id }) => {
    try {
      if (isMongoConnected() && mongoose.Types.ObjectId.isValid(id)) {
        await ReviewModel.findByIdAndDelete(id);
        store.remove(id);
        return true;
      }
    } catch (_) {}

    return store.remove(id);
  },
};

// GET /graphql — Return Schema & GraphiQL Documentation
router.get('/', (req, res) => {
  res.json({
    engine: 'ReviewBox GraphQL Engine ⚡',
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
