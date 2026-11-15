// Temporary in-memory data store with tagging, recommendation signals, and review requests.
// API contract support for GET, POST, PUT, DELETE /api/reviews

let reviews = [
  {
    id: 1,
    vendorName: 'Shams Mess',
    category: 'Mess',
    area: 'Zakir Hossain Road',
    stars: 4,
    body: 'Clean rooms and good food quality.',
    userName: 'Tanvir Ahmed',
    tags: ['#BudgetFriendly', '#CleanFood', '#NearCampus'],
    isRequest: false,
    createdAt: '2026-09-28T10:00:00Z',
    commentsList: [{ id: 'c_1', name: 'Rafiul', text: 'Wifi could be a bit faster though.', time: '1h' }],
  },
  {
    id: 2,
    vendorName: 'Green Life Mess',
    category: 'Mess',
    area: '2 No. Gate',
    stars: 0,
    body: 'Asking Friends: Has anyone lived in Green Life Mess recently? How is the water supply and wifi speed?',
    userName: 'Sadaf Karim',
    tags: ['#FastWifi', '#NearCampus', '#BudgetFriendly'],
    isRequest: true,
    targetItemName: 'Green Life Mess',
    createdAt: '2026-09-28T09:30:00Z',
    commentsList: [{ id: 'c_req_1', name: 'Tanvir', text: 'Water supply is 24/7. Wifi gets 15Mbps average.', time: '45m' }],
  },
  {
    id: 3,
    vendorName: 'CU Food Court',
    category: 'Restaurant',
    area: 'University Area',
    stars: 4,
    body: 'Affordable and tasty, gets crowded at lunch.',
    userName: 'Mim Chowdhury',
    tags: ['#CleanFood', '#StudentDiscount'],
    isRequest: false,
    createdAt: '2026-09-27T08:30:00Z',
    commentsList: [{ id: 'c_2', name: 'Mim', text: 'Their borhani is also amazing!', time: '3h' }],
  },
  {
    id: 4,
    vendorName: 'Al-Madina Mess',
    category: 'Mess',
    area: 'University Area',
    stars: 4,
    body: 'Decent price, average food variety.',
    userName: 'Rafiul Islam',
    tags: ['#BudgetFriendly'],
    isRequest: false,
    createdAt: '2026-09-26T14:00:00Z',
    commentsList: [],
  },
  {
    id: 5,
    vendorName: 'Prabartak Girls Mess',
    category: 'Mess',
    area: 'Prabartak',
    stars: 5,
    body: 'Safe environment, CCTV at entrance, food quality above average.',
    userName: 'Nusrat Jahan',
    tags: ['#GirlsMess', '#ACRoom', '#QuietPlace'],
    isRequest: false,
    createdAt: '2026-09-25T09:15:00Z',
    commentsList: [{ id: 'c_3', name: 'Nusrat', text: 'Been here 1 year, highly recommend!', time: '20h' }],
  },
  {
    id: 6,
    vendorName: 'Laptop Studio CU',
    category: 'Gadget',
    area: 'Reazuddin Bazar',
    stars: 5,
    body: 'Good deals on refurbished laptops and SSD upgrades.',
    userName: 'Shanto Barua',
    tags: ['#GoodService', '#StudentDiscount'],
    isRequest: false,
    createdAt: '2026-09-24T11:45:00Z',
    commentsList: [],
  },
];

let nextId = Math.max(0, ...reviews.map((r) => Number(r.id) || 0)) + 1;

function getAll() {
  return reviews;
}

function getById(id) {
  return reviews.find((r) => r.id === Number(id));
}

function create(data) {
  const review = {
    id: nextId++,
    createdAt: new Date().toISOString(),
    commentsList: [],
    tags: data.tags || [],
    isRequest: Boolean(data.isRequest),
    targetItemName: data.targetItemName || null,
    ...data,
  };
  reviews.unshift(review);
  return review;
}

function update(id, data) {
  const index = reviews.findIndex((r) => r.id === Number(id));
  if (index === -1) return null;
  // Ignore undefined values so a partial update cannot erase existing fields.
  const changes = Object.fromEntries(
    Object.entries(data || {}).filter(([, value]) => value !== undefined),
  );
  reviews[index] = { ...reviews[index], ...changes, updatedAt: new Date().toISOString() };
  return reviews[index];
}

function remove(id) {
  const index = reviews.findIndex((r) => r.id === Number(id));
  if (index === -1) return false;
  reviews.splice(index, 1);
  return true;
}

function addComment(reviewId, commentData) {
  const review = getById(Number(reviewId));
  if (!review) return null;
  if (!review.commentsList) review.commentsList = [];
  const comment = {
    id: 'c_' + Date.now() + '_' + Math.random().toString(36).slice(2, 8),
    name: commentData.name || 'Anonymous',
    text: commentData.text,
    time: 'Just now',
    createdAt: new Date().toISOString(),
  };
  review.commentsList.unshift(comment);
  return comment;
}

function updateComment(reviewId, commentId, text) {
  const review = getById(Number(reviewId));
  if (!review || !review.commentsList) return null;
  const comment = review.commentsList.find((c) => c.id === commentId);
  if (!comment) return null;
  comment.text = text;
  comment.updatedAt = new Date().toISOString();
  return comment;
}

function removeComment(reviewId, commentId) {
  const review = getById(Number(reviewId));
  if (!review || !review.commentsList) return false;
  const index = review.commentsList.findIndex((c) => c.id === commentId);
  if (index === -1) return false;
  review.commentsList.splice(index, 1);
  return true;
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
};
