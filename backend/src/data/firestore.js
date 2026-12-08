const admin = require('firebase-admin');

// Initialize Firebase Admin SDK for ReviewBox Backend
if (!admin.apps.length) {
  try {
    admin.initializeApp({
      projectId: 'device-streaming-b80fd260',
    });
    console.log('✅ Firebase Admin SDK initialized for ReviewBox Backend (Project: device-streaming-b80fd260)');
  } catch (e) {
    console.error('❌ Firebase Admin Initialization Error:', e.message);
  }
}

const firestore = admin.apps.length ? admin.firestore() : null;

module.exports = {
  admin,
  firestore,
};
