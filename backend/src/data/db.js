const mongoose = require('mongoose');

const initialSeedReviews = [
  {
    vendorName: 'Shams Mess',
    category: 'Mess',
    area: 'Zakir Hossain Road',
    stars: 4.8,
    body: 'SubhanAllah! Highly recommend Shams Mess for university students. Extremely clean rooms, high-speed Wi-Fi for studying, and fresh halal food served 3 times daily. Monthly meal system is very affordable (৳ 3,400/month)! #BudgetFriendly #CleanFood #NearCampus #FastWifi',
    userName: 'Md. Alamin Molla',
    tags: ['#BudgetFriendly', '#CleanFood', '#NearCampus', '#FastWifi'],
    isRequest: false,
    up: 42,
    down: 1,
    commentsList: [
      { id: 'c_1', name: 'Tariq Hasan', text: 'Brother Alamin, do they have 24/7 generator backup during summer?', time: '1h' },
      { id: 'c_2', name: 'Md. Alamin Molla', text: 'Yes Tariq! Instant IPS generator backup for fans and lights.', time: '45m' },
    ],
  },
  {
    vendorName: 'Kacchi Bhai GEC',
    category: 'Restaurant',
    area: 'GEC Circle',
    stars: 5.0,
    body: 'Alhamdulillah! Celebrating our CSE semester finals at Kacchi Bhai GEC. The mutton kacchi biryani was cooked to perfection with tender mutton, aromatic basmati rice, and cold borhani. Must try for campus treats! #CleanFood #StudentDiscount #GoodService',
    userName: 'Tariq Hasan',
    tags: ['#CleanFood', '#StudentDiscount', '#GoodService'],
    isRequest: false,
    up: 38,
    down: 0,
    commentsList: [
      { id: 'c_3', name: 'Omar Farooq', text: 'Is there any student ID discount available?', time: '2h' },
      { id: 'c_4', name: 'Tariq Hasan', text: 'Yes! 10% discount on showing CU Student ID card.', time: '1h' },
    ],
  },
  {
    vendorName: 'Green Life Mess',
    category: 'Mess',
    area: '2 No. Gate',
    stars: 4.5,
    body: 'Green Life Mess has been my home for 2 years now. Peaceful environment for study, attached bathroom options, and delicious fish curry on Fridays. Mess manager Md. Rashid uncle is very cooperative. #QuietPlace #CleanFood #ACRoom',
    userName: 'Omar Farooq',
    tags: ['#QuietPlace', '#CleanFood', '#ACRoom'],
    isRequest: false,
    up: 29,
    down: 0,
    commentsList: [],
  },
  {
    vendorName: 'CU Food Court',
    category: 'Restaurant',
    area: 'University Area',
    stars: 4.2,
    body: 'Quick lunch spot right near the Science Faculty! Hot parathas, dal, and fresh tea between lectures. Very economic pricing for everyday student lunch. #NearCampus #BudgetFriendly',
    userName: 'Hamza Rahman',
    tags: ['#NearCampus', '#BudgetFriendly'],
    isRequest: false,
    up: 19,
    down: 0,
    commentsList: [],
  },
  {
    vendorName: 'Laptop Studio CU',
    category: 'Gadget',
    area: 'Reazuddin Bazar',
    stars: 4.9,
    body: 'Upgraded my laptop SSD and RAM here for programming projects. Quick 2-hour service, genuine warranty, and student-friendly pricing. Recommended for all CSE students! #GoodService #StudentDiscount',
    userName: 'Zayd Al-Mansur',
    tags: ['#GoodService', '#StudentDiscount'],
    isRequest: false,
    up: 31,
    down: 1,
    commentsList: [],
  },
  {
    vendorName: 'Chattogram Campus Area',
    category: 'Accommodation',
    area: '2 No. Gate',
    stars: 0,
    body: 'Assalamu Alaikum brothers! Looking for an AC single room mess near 2 No. Gate or 1 No. Gate with fast Wi-Fi and quiet atmosphere for Masters study. Any recommendations? 🤝 #ACRoom #QuietPlace #NearCampus',
    userName: 'Bilal Hossain',
    tags: ['#ACRoom', '#QuietPlace', '#NearCampus'],
    isRequest: true,
    targetItemName: 'Chattogram Campus Area',
    up: 15,
    down: 0,
    commentsList: [
      { id: 'c_5', name: 'Md. Alamin Molla', text: 'Check out Shams Mess near Zakir Hossain Road brother, single AC rooms are available!', time: '3h' },
    ],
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
    up: { type: Number, default: 0 },
    down: { type: Number, default: 0 },
    reactions: { type: Map, of: String, default: {} },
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
