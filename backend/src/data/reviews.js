// Persistent initial seed review store for ReviewBox Backend (Islamic Male Names)
// API contract support for GET, POST, PUT, DELETE /api/reviews

let reviews = [
  {
    id: 1,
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
    createdAt: '2026-09-28T10:00:00Z',
    reactions: {},
    commentsList: [
      { id: 'c_1', name: 'Tariq Hasan', text: 'Brother Alamin, do they have 24/7 generator backup during summer?', time: '1h' },
      { id: 'c_2', name: 'Md. Alamin Molla', text: 'Yes Tariq! Instant IPS generator backup for fans and lights.', time: '45m' },
    ],
  },
  {
    id: 2,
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
    createdAt: '2026-09-28T09:30:00Z',
    reactions: {},
    commentsList: [
      { id: 'c_3', name: 'Omar Farooq', text: 'Is there any student ID discount available?', time: '2h' },
      { id: 'c_4', name: 'Tariq Hasan', text: 'Yes! 10% discount on showing CU Student ID card.', time: '1h' },
    ],
  },
  {
    id: 3,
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
    createdAt: '2026-09-27T08:30:00Z',
    reactions: {},
    commentsList: [],
  },
  {
    id: 4,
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
    createdAt: '2026-09-26T14:00:00Z',
    reactions: {},
    commentsList: [],
  },
  {
    id: 5,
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
    createdAt: '2026-09-25T09:15:00Z',
    reactions: {},
    commentsList: [],
  },
  {
    id: 6,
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
    createdAt: '2026-09-24T11:45:00Z',
    reactions: {},
    commentsList: [
      { id: 'c_5', name: 'Md. Alamin Molla', text: 'Check out Shams Mess near Zakir Hossain Road brother, single AC rooms are available!', time: '3h' },
    ],
  },
];

let nextId = Math.max(0, ...reviews.map((r) => Number(r.id) || 0)) + 1;

function getAll() {
  return reviews;
}

function getById(id) {
  return reviews.find((r) => String(r.id) === String(id) || String(r._id) === String(id));
}

function create(data) {
  const review = {
    id: data.id || nextId++,
    createdAt: new Date().toISOString(),
    commentsList: data.commentsList || [],
    tags: data.tags || [],
    isRequest: Boolean(data.isRequest),
    targetItemName: data.targetItemName || null,
    up: data.up || 0,
    down: data.down || 0,
    reactions: data.reactions || {},
    ...data,
  };
  reviews.unshift(review);
  return review;
}

function update(id, data) {
  const index = reviews.findIndex((r) => String(r.id) === String(id) || String(r._id) === String(id));
  if (index === -1) return null;
  const changes = Object.fromEntries(
    Object.entries(data || {}).filter(([, value]) => value !== undefined),
  );
  reviews[index] = { ...reviews[index], ...changes, updatedAt: new Date().toISOString() };
  return reviews[index];
}

function remove(id) {
  const index = reviews.findIndex((r) => String(r.id) === String(id) || String(r._id) === String(id));
  if (index === -1) return false;
  reviews.splice(index, 1);
  return true;
}

function addComment(reviewId, commentData) {
  const review = getById(reviewId);
  if (!review) return null;
  if (!review.commentsList) review.commentsList = [];
  const comment = {
    id: commentData.id || ('c_' + Date.now() + '_' + Math.random().toString(36).slice(2, 8)),
    name: commentData.name || 'Anonymous',
    text: commentData.text,
    time: commentData.time || 'Just now',
    createdAt: new Date().toISOString(),
  };
  review.commentsList.unshift(comment);
  return comment;
}

function updateComment(reviewId, commentId, text) {
  const review = getById(reviewId);
  if (!review || !review.commentsList) return null;
  const comment = review.commentsList.find((c) => String(c.id) === String(commentId));
  if (!comment) return null;
  comment.text = text;
  comment.updatedAt = new Date().toISOString();
  return comment;
}

function removeComment(reviewId, commentId) {
  const review = getById(reviewId);
  if (!review || !review.commentsList) return false;
  const index = review.commentsList.findIndex((c) => String(c.id) === String(commentId));
  if (index === -1) return false;
  review.commentsList.splice(index, 1);
  return true;
}

function reactToReview(reviewId, reactionType, userName) {
  const review = getById(reviewId);
  if (!review) return null;

  if (!review.reactions) review.reactions = {};

  const prevReaction = review.reactions[userName];
  if (prevReaction === reactionType || reactionType === 'none') {
    delete review.reactions[userName];
    if (review.up > 0) review.up--;
  } else {
    if (!prevReaction) {
      review.up++;
    }
    review.reactions[userName] = reactionType;
  }

  return { up: review.up, down: review.down, reactions: review.reactions };
}

module.exports = {
  getAll,
  getById,
  create,
  update,
  remove,
  addComment,
  updateComment,
  removeComment,
  reactToReview,
};
