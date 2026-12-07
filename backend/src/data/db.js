const mongoose = require('mongoose');

const initialSeedReviews = [];

// Mongoose Review Schema Definition
const reviewSchema = new mongoose.Schema(
  {
    vendorName: { type: String, required: true },
    category: { type: String, required: true },
    area: { type: String, default: '' },
    stars: { type: Number, default: 0 },
    body: { type: String, required: true },
    userName: { type: String, default: 'Anonymous' },
    tags: [{ type: String }],
    isRequest: { type: Boolean, default: false },
    targetItemName: { type: String, default: null },
    commentsList: [
      {
        id: { type: String },
        name: { type: String },
        text: { type: String },
        time: { type: String, default: 'Just now' },
        createdAt: { type: Date, default: Date.now },
      },
    ],
  },
  { timestamps: true }
);

const ReviewModel = mongoose.models.Review || mongoose.model('Review', reviewSchema);

/**
 * Seed initial review data into MongoDB Atlas
 */
async function seedInitialData() {
  try {
    const count = await ReviewModel.countDocuments();
    if (count === 0 && initialSeedReviews.length > 0) {
      console.log('🌱 Seeding initial review records into MongoDB Atlas database...');
      await ReviewModel.insertMany(initialSeedReviews);
      console.log('✅ MongoDB Atlas seeded with initial review data successfully!');
    }
  } catch (err) {
    console.error('❌ Data Seeding Error:', err.message);
  }
}

/**
 * MongoDB Atlas Connection Manager for ReviewBox Backend.
 * Automatically connects when MONGODB_URI is provided.
 */
async function connectDB() {
  const mongoURI = process.env.MONGODB_URI;

  if (!mongoURI) {
    console.log('ℹ️ MONGODB_URI environment variable not detected. Running with high-performance memory store.');
    return false;
  }

  try {
    await mongoose.connect(mongoURI);
    console.log('✅ Connected to MongoDB Atlas Cloud Database successfully!');
    await seedInitialData();
    return true;
  } catch (error) {
    console.error('❌ MongoDB Atlas Connection Error:', error.message);
    return false;
  }
}

module.exports = {
  connectDB,
  seedInitialData,
  ReviewModel,
  initialSeedReviews,
};
