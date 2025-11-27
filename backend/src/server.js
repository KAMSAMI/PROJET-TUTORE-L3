require('dotenv').config();
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');

// ⚠️ On ne charge plus verifyToken
// const verifyToken = require('./middleware/verifyToken');

// Routes
const facilitiesRoutes = require('./routes/facilities');
const firstAidRoutes = require('./routes/firstaid');
const alertsRoutes = require('./routes/alerts');
const feedbackRoutes = require('./routes/feedback');
const interactionsRoutes = require('./routes/interactions');
const visitConfirmationsRoutes = require('./routes/visit-confirmations');
const statsRoutes = require('./routes/stats');

const app = express();

app.use(cors());
app.use(morgan('dev'));
app.use(express.json());

// Health check
app.get('/health', (req, res) => 
  res.json({ status: 'OK', backend: 'Express + Firestore' })
);

// 🚀 Toutes les routes sont publiques (sans token)
app.use('/facilities', facilitiesRoutes);
app.use('/firstaid', firstAidRoutes);
app.use('/alerts', alertsRoutes);
app.use('/feedback', feedbackRoutes);
app.use('/interactions', interactionsRoutes);
app.use('/visit-confirmations', visitConfirmationsRoutes);
app.use('/stats', statsRoutes);

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(` Server running on port ${PORT}`);
});

module.exports = app; // Pour Cloud Functions