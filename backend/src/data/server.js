const express = require('express');
const cors = require('cors');
const reviewsRouter = require('../routes/reviews.routes');

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

// Health check
app.get('/', (req, res) => {
  res.json({ status: 'ok', message: 'ReviewBox API is running' });
});

// RESTful routes
app.use('/api/reviews', reviewsRouter);

app.listen(PORT, () => {
  console.log(`ReviewBox API running on http://localhost:${PORT}`);
});