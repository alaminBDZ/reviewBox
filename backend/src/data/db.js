const mongoose = require('mongoose');

/**
 * MongoDB Atlas Connection Manager for ReviewBox Backend.
 * Automatically connects when MONGODB_URI is provided in Render Environment Variables.
 */
async function connectDB() {
  const mongoURI = process.env.MONGODB_URI;

  if (!mongoURI) {
    console.log('ℹ️ MONGODB_URI environment variable not detected. Running with high-performance memory store.');
    return false;
  }

  try {
    await mongoose.connect(mongoURI, {
      useNewUrlParser: true,
      useUnifiedTopology: true,
    });
    console.log('✅ Connected to MongoDB Atlas Cloud Database successfully!');
    return true;
  } catch (error) {
    console.error('❌ MongoDB Atlas Connection Error:', error.message);
    return false;
  }
}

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

module.exports = {
  connectDB,
  ReviewModel,
};
