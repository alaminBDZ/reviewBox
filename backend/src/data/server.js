const express = require('express');
const cors = require('cors');
const reviewsRouter = require('../routes/reviews.routes');
const graphqlRouter = require('../routes/graphql.routes');

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

// Health check
app.get('/', (req, res) => {
  res.json({
    status: 'ok',
    message: 'ReviewBox API with RESTful & GraphQL support is running ⚡',
    endpoints: {
      rest: '/api/reviews',
      graphql: '/graphql',
    },
  });
});

// RESTful API routes
app.use('/api/reviews', reviewsRouter);

// GraphQL API route
app.use('/graphql', graphqlRouter);

app.listen(PORT, () => {
  console.log(`ReviewBox API (REST & GraphQL) running on http://localhost:${PORT}`);
});
