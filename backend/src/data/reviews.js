// Real-Time Dynamic Review Store for ReviewBox Backend.
// API contract support for GET, POST, PUT, DELETE /api/reviews

let reviews = [];
let nextId = 1;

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
