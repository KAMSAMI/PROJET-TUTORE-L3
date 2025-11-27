const express = require('express');
const router = express.Router();
const { db } = require('../config/firebaseAdmin');

router.post('/', async (req, res) => {
  try {
    const { type, user_id, resource_id, resource_type } = req.body;
    await db.collection('interactions').add({
      type,
      userId: user_id,
      resourceId: resource_id,
      resourceType: resource_type,
      timestamp: new Date().toISOString(),
    });
    res.status(201).json({ message: 'Interaction logged' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;