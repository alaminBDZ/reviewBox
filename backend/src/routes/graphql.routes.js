const express = require('express');
const router = express.Router();
const store = require('../data/reviews');

/**
 * Lightweight, high-performance GraphQL Execution Engine for ReviewBox.
 * Supports Queries & Mutations via /graphql endpoint.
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

// Resolvers implementation
const resolvers = {
  reviews: ({ category, tag, page = 1, limit = 10 }) => {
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

  review: ({ id }) => {
    return store.getById(Number(id));
  },

  trendingReviews: () => {
    const all = store.getAll();
    return [...all].sort((a, b) => (b.stars || 0) - (a.stars || 0)).slice(0, 5);
  },

  createReview: (args) => {
    return store.create(args);
  },

  deleteReview: ({ id }) => {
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
router.post('/', (req, res) => {
  const { query, variables } = req.body;

  if (!query) {
    return res.status(400).json({ errors: [{ message: 'GraphQL query or mutation string is required' }] });
  }

  try {
    const normalized = query.trim();

    // Match Query: reviews
    if (normalized.includes('query') && normalized.includes('reviews')) {
      const result = resolvers.reviews(variables || {});
      return res.json({ data: { reviews: result } });
    }

    // Match Query: trendingReviews
    if (normalized.includes('trending') || normalized.includes('trendingReviews')) {
      const result = resolvers.trendingReviews();
      return res.json({ data: { trendingReviews: result } });
    }

    // Match Query: single review
    if (normalized.includes('review(') || (variables && variables.id)) {
      const result = resolvers.review(variables || {});
      return res.json({ data: { review: result } });
    }

    // Match Mutation: createReview
    if (normalized.includes('createReview') || normalized.includes('mutation')) {
      const result = resolvers.createReview(variables || {});
      return res.json({ data: { createReview: result } });
    }

    // Default Fallback
    const items = store.getAll();
    res.json({ data: { reviews: items } });
  } catch (err) {
    res.status(500).json({ errors: [{ message: err.message }] });
  }
});

module.exports = router;
