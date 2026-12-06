const mongoose = require('mongoose');

const initialSeedReviews = [
  {
    vendorName: 'Shams Mess',
    category: 'Mess',
    area: 'Zakir Hossain Road',
    stars: 4,
    body: 'Clean rooms and good food quality.',
    userName: 'Tanvir Ahmed',
    tags: ['#BudgetFriendly', '#CleanFood', '#NearCampus'],
    isRequest: false,
    commentsList: [{ id: 'c_1', name: 'Rafiul', text: 'Wifi could be a bit faster though.', time: '1h' }],
  },
  {
    vendorName: 'Green Life Mess',
    category: 'Mess',
    area: '2 No. Gate',
    stars: 0,
    body: 'Asking Friends: Has anyone lived in Green Life Mess recently? How is the water supply and wifi speed?',
    userName: 'Sadaf Karim',
    tags: ['#FastWifi', '#NearCampus', '#BudgetFriendly'],
    isRequest: true,
    targetItemName: 'Green Life Mess',
    commentsList: [{ id: 'c_req_1', name: 'Tanvir', text: 'Water supply is 24/7. Wifi gets 15Mbps average.', time: '45m' }],
  },
  {
    vendorName: 'CU Food Court',
    category: 'Restaurant',
    area: 'University Area',
    stars: 4,
    body: 'Affordable and tasty, gets crowded at lunch.',
    userName: 'Mim Chowdhury',
    tags: ['#CleanFood', '#StudentDiscount'],
    isRequest: false,
    commentsList: [{ id: 'c_2', name: 'Mim', text: 'Their borhani is also amazing!', time: '3h' }],
  },
  {
    vendorName: 'Al-Madina Mess',
    category: 'Mess',
    area: 'University Area',
    stars: 4,
    body: 'Decent price, average food variety.',
    userName: 'Rafiul Islam',
    tags: ['#BudgetFriendly'],
    isRequest: false,
    commentsList: [],
  },
  {
    vendorName: 'Prabartak Girls Mess',
    category: 'Mess',
    area: 'Prabartak',
    stars: 5,
    body: 'Safe environment, CCTV at entrance, food quality above average.',
    userName: 'Nusrat Jahan',
    tags: ['#GirlsMess', '#ACRoom', '#QuietPlace'],
    isRequest: false,
    commentsList: [{ id: 'c_3', name: 'Nusrat', text: 'Been here 1 year, highly recommend!', time: '20h' }],
  },
  {
    vendorName: 'Laptop Studio CU',
    category: 'Gadget',
    area: 'Reazuddin Bazar',
    stars: 5,
    body: 'Good deals on refurbished laptops and SSD upgrades.',
    userName: 'Shanto Barua',
    tags: ['#GoodService', '#StudentDiscount'],
    isRequest: false,
    commentsList: [],
  },
];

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
    if (count === 0) {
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
 * Automatically connects and seeds when MONGODB_URI is provided.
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
