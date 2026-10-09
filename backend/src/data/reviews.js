// Temporary in-memory data store.
// TODO: replace with real MySQL queries (see database/schema.sql) once DB is connected.
// NOTE: The API contract (GET /api/reviews?page=&limit=&category=) will stay
// exactly the same after that swap — only this file's internals change.

let reviews = [
  { id: 1, vendorName: 'Shams Mess', category: 'Mess', area: 'Zakir Hossain Road', stars: 4, body: 'Clean rooms and good food quality.', userName: 'Tanmoy Hasan', createdAt: '2026-09-28T10:00:00Z' },
  { id: 2, vendorName: 'CU Food Court', category: 'Restaurant', area: 'University Area', stars: 4, body: 'Affordable and tasty, gets crowded at lunch.', userName: 'Mim Chowdhury', createdAt: '2026-09-27T08:30:00Z' },
  { id: 3, vendorName: 'Al-Madina Mess', category: 'Mess', area: 'University Area', stars: 4, body: 'Decent price, average food variety.', userName: 'Rafiul Islam', createdAt: '2026-09-26T14:00:00Z' },
  { id: 4, vendorName: 'Green Life Mess', category: 'Mess', area: '2 No. Gate', stars: 5, body: 'Best mess near campus, highly recommend.', userName: 'Nusrat Jahan', createdAt: '2026-09-25T09:15:00Z' },
  { id: 5, vendorName: 'Laptop Studio CU', category: 'Gadget', area: 'Reazuddin Bazar', stars: 5, body: 'Good deals on refurbished laptops.', userName: 'Shanto Barua', createdAt: '2026-09-24T11:45:00Z' },
  { id: 6, vendorName: 'Kacchi Bhai', category: 'Restaurant', area: 'GEC Circle', stars: 5, body: 'Best kacchi in town, worth the wait.', userName: 'Farhan Kabir', createdAt: '2026-09-23T13:20:00Z' },
  { id: 7, vendorName: 'CU Computer Zone', category: 'Gadget', area: 'University Area', stars: 4, body: 'Reliable repair service, fair pricing.', userName: 'Tanvir Ahmed', createdAt: '2026-09-22T16:10:00Z' },
  { id: 8, vendorName: 'Zaman Hotel', category: 'Restaurant', area: 'Anderkilla', stars: 4, body: 'Old-town flavor, great beef bhuna.', userName: 'Nafis Ahmed', createdAt: '2026-09-21T12:00:00Z' },
  { id: 9, vendorName: 'Prabartak Girls Mess', category: 'Mess', area: 'Prabartak', stars: 5, body: 'Safe and clean, great for female students.', userName: 'Farhan Sadik', createdAt: '2026-09-20T09:00:00Z' },
  { id: 10, vendorName: 'Gadget Hub', category: 'Gadget', area: 'Reazuddin Bazar', stars: 4, body: 'Good accessories collection at fair price.', userName: 'Mim Chowdhury', createdAt: '2026-09-19T10:30:00Z' },
  { id: 11, vendorName: 'Chawkbazar Firni House', category: 'Restaurant', area: 'Chawkbazar', stars: 4, body: 'Famous for firni and haleem.', userName: 'Tanmoy Hasan', createdAt: '2026-09-18T18:00:00Z' },
  { id: 12, vendorName: 'CUET Canteen Mess', category: 'Mess', area: 'CUET', stars: 3, body: 'Affordable but repetitive menu.', userName: 'Shanto Barua', createdAt: '2026-09-17T08:00:00Z' },
  { id: 13, vendorName: 'Nasirabad Boys Mess', category: 'Mess', area: 'Nasirabad', stars: 4, body: 'Homely food and cooperative owner.', userName: 'Rafiul Islam', createdAt: '2026-09-16T09:00:00Z' },
  { id: 14, vendorName: 'Agrabad Mobile Zone', category: 'Gadget', area: 'Agrabad', stars: 4, body: 'Good repair turnaround time.', userName: 'Nafis Ahmed', createdAt: '2026-09-15T10:00:00Z' },
  { id: 15, vendorName: 'Bismillah Hotel', category: 'Restaurant', area: 'Chawkbazar', stars: 4, body: 'Classic biryani, consistent taste.', userName: 'Farhan Sadik', createdAt: '2026-09-14T11:00:00Z' },
  { id: 16, vendorName: 'Panchlaish Mess', category: 'Mess', area: 'Panchlaish', stars: 4, body: 'Good location, slightly pricey.', userName: 'Mim Chowdhury', createdAt: '2026-09-13T12:00:00Z' },
  { id: 17, vendorName: 'Khulshi Gadget Point', category: 'Gadget', area: 'Khulshi', stars: 3, body: 'Average service, decent prices.', userName: 'Tanvir Ahmed', createdAt: '2026-09-12T13:00:00Z' },
  { id: 18, vendorName: 'Jamal Khan Food Street', category: 'Restaurant', area: 'Jamal Khan', stars: 5, body: 'Street food heaven, must visit.', userName: 'Shanto Barua', createdAt: '2026-09-11T14:00:00Z' },
  { id: 19, vendorName: 'Halishahar Mess', category: 'Mess', area: 'Halishahar', stars: 3, body: 'Basic facilities, budget friendly.', userName: 'Nusrat Jahan', createdAt: '2026-09-10T15:00:00Z' },
  { id: 20, vendorName: 'GEC Electronics', category: 'Gadget', area: 'GEC Circle', stars: 4, body: 'Wide variety of accessories.', userName: 'Tanmoy Hasan', createdAt: '2026-09-09T16:00:00Z' },
  { id: 21, vendorName: 'Oxygen Food Court', category: 'Restaurant', area: 'Oxygen', stars: 4, body: 'Good for group hangouts.', userName: 'Rafiul Islam', createdAt: '2026-09-08T17:00:00Z' },
  { id: 22, vendorName: 'Muradpur Mess House', category: 'Mess', area: 'Muradpur', stars: 4, body: 'Clean kitchen, tasty daily menu.', userName: 'Nafis Ahmed', createdAt: '2026-09-07T18:00:00Z' },
  { id: 23, vendorName: 'Pahartali Tech Shop', category: 'Gadget', area: 'Pahartali', stars: 3, body: 'Limited stock but fair pricing.', userName: 'Farhan Sadik', createdAt: '2026-09-06T19:00:00Z' },
  { id: 24, vendorName: 'Bahaddarhat Biryani House', category: 'Restaurant', area: 'Bahaddarhat', stars: 5, body: 'Incredible biryani, highly recommend.', userName: 'Mim Chowdhury', createdAt: '2026-09-05T20:00:00Z' },
  { id: 25, vendorName: 'EPZ Student Mess', category: 'Mess', area: 'EPZ', stars: 4, body: 'Great for working students nearby.', userName: 'Tanvir Ahmed', createdAt: '2026-09-04T21:00:00Z' },
];

let nextId = reviews.length + 1;

function getAll() {
  return reviews;
}

function getById(id) {
  return reviews.find((r) => r.id === id);
}

function create(data) {
  const review = { id: nextId++, createdAt: new Date().toISOString(), ...data };
  reviews.unshift(review);
  return review;
}

module.exports = { getAll, getById, create };