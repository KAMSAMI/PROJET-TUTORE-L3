const express = require('express');
const router = express.Router();
const { db } = require('../config/firebaseAdmin');

router.post('/', async (req, res) => {
  try {
    const { user_id, facility_id, latitude, longitude } = req.body;
    await db.collection('visit-confirmations').add({
      userId: user_id,
      facilityId: facility_id,
      latitude,
      longitude,
      timestamp: new Date().toISOString(),
    });
    res.status(201).json({ message: 'Visit confirmed' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;