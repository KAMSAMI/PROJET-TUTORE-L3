const express = require('express');
const router = express.Router();
const { db } = require('../config/firebaseAdmin');
const geolib = require('geolib');

// Get facilities, filter by type, open now, nearby
router.get('/', async (req, res) => {
  try {
    const snapshot = await db.collection('medical_facilities').get();
    let facilities = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));

    // Filter type
    if (req.query.type) {
      facilities = facilities.filter(f => f.type === req.query.type);
    }

    // Open now (parse hours)
    if (req.query.openNow === 'true') {
      const now = new Date();
      facilities = facilities.filter(f => {
        // Parse f.hours and check if open (implémenter logic)
        return true; // Placeholder
      });
    }

    // Nearby (if lat/lng provided)
    if (req.query.lat && req.query.lng) {
      const userLoc = { latitude: parseFloat(req.query.lat), longitude: parseFloat(req.query.lng) };
      facilities = facilities.map(f => ({
        ...f,
        distance: geolib.getDistance(userLoc, { latitude: f.latitude, longitude: f.longitude }) / 1000
      })).sort((a, b) => a.distance - b.distance);
    }

    res.json(facilities);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;