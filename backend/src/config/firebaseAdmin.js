const admin = require('firebase-admin');
const serviceAccount = require('../../firebase-service-account.json'); // Télécharge de Firebase

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();
module.exports = { admin, db };