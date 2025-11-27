const express = require('express');
const router = express.Router();
const { db } = require('../config/firebaseAdmin');

// Get stats, filter by period/type
router.get('/', async (req, res) => {
  try {
    let query = db.collection('interactions');
    if (req.query.type) {
      query = query.where('type', '==', req.query.type);
    }
    // Add period filter (e.g., timestamp > date)
    if (req.query.period) {
      // Implémenter based on period (day, week...)
    }
    const snapshot = await query.get();
    const stats = {};
    snapshot.docs.forEach(doc => {
      const type = doc.data().type;
      stats[type] = (stats[type] || 0) + 1;
    });

    const usersSnap = await db.collection('users').get(); // Assume users collection
    const visitsSnap = await db.collection('visit-confirmations').get();
    const alertsSnap = await db.collection('alerts').get();

    res.json({
      stats,
      total_users: usersSnap.size,
      confirmed_visits: visitsSnap.size,
      alerts_sent: alertsSnap.size,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;