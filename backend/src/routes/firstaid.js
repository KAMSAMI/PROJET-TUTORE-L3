const express = require('express');
const router = express.Router();
const { db } = require('../config/firebaseAdmin');

// Get first aid instructions, filter by category
router.get('/', async (req, res) => {
  try {
    let query = db.collection('first_aid_instructions');
    if (req.query.category) {
      query = query.where('category', '==', req.query.category);
    }
    const snapshot = await query.get();
    const instructions = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    res.json(instructions);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;