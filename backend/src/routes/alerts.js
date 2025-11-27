const express = require('express');
const router = express.Router();
const { db } = require('../config/firebaseAdmin');
const twilio = require('twilio');
const client = new twilio(process.env.TWILIO_SID, process.env.TWILIO_AUTH_TOKEN);

// Post new alert, send SMS to default emergency phone
router.post('/', async (req, res) => {
  try {
    const { user_id, type, latitude, longitude } = req.body;

    // Validation basique (sans phone)
    if (!user_id || !type || !latitude || !longitude) {
      return res.status(400).json({ error: 'Missing required fields (user_id, type, latitude, longitude)' });
    }

    // Sauvegarde dans Firestore
    const alertRef = await db.collection('alerts').add({
      userId: user_id,
      type,
      latitude,
      longitude,
      status: 'pending',
      timestamp: new Date().toISOString(),
    });

    // Envoi SMS via Twilio vers un numéro par défaut
    await client.messages.create({
      body: `🚨 Urgence médicale (${type}) signalée à (${latitude}, ${longitude})`,
      from: process.env.TWILIO_PHONE,            // ton numéro Twilio
      to: process.env.EMERGENCY_PHONE,   // ✅ numéro par défaut
    });

    res.status(201).json({ id: alertRef.id, message: 'Alert sent successfully' });
  } catch (error) {
    console.error('❌ Error sending alert:', error.message);
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;