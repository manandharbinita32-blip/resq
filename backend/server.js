
const express = require('express');
const cors = require('cors');
const db = require('./config/db');
const reportRoutes = require('./routes/reportRoutes');

const app = express();

app.use(cors());
app.use(express.json());

// Test backend
app.get('/', (req, res) => {
  res.send('ResQ Backend is running successfully!');
});

// Test MySQL
app.get('/test-db', (req, res) => {
  db.query('SELECT 1', (error) => {
    if (error) {
      return res.status(500).send('MySQL connection failed');
    }

    res.send('ResQ MySQL database connected successfully!');
  });
});

// Reports API
app.use('/api/reports', reportRoutes);

const PORT = 3000;

app.listen(PORT, '0.0.0.0', () => {
  console.log(`ResQ server running on port ${PORT}`);
});
