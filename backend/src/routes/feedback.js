const express = require('express');
const router = express.Router();
const { db } = require('../config/firebaseAdmin');

router.post('/', async (req, res) => {
  try {
    const { message, category } = req.body;
    await db.collection('feedbacks').add({
      message,
      category,
      timestamp: new Date().toISOString(),
    });
    res.status(201).json({ message: 'Feedback submitted' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;