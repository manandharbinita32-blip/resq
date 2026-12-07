
const express = require('express');
const router = express.Router();
const db = require('../config/db');

// 1. Get all reports
router.get('/', (req, res) => {
  const sql = 'SELECT * FROM reports ORDER BY created_at DESC';

  db.query(sql, (error, results) => {
    if (error) {
      return res.status(500).json({ error: error.message });
    }

    res.json(results);
  });
});

// 2. Get reports by Firebase UID
router.get('/user/:firebase_uid', (req, res) => {
  const { firebase_uid } = req.params;

  const sql = 'SELECT * FROM reports WHERE firebase_uid = ? ORDER BY created_at DESC';

  db.query(sql, [firebase_uid], (error, results) => {
    if (error) {
      return res.status(500).json({ error: error.message });
    }

    res.json(results);
  });
});

// 3. Submit a new report
router.post('/', (req, res) => {
  const { firebase_uid, title, description, location } = req.body;

  if (!firebase_uid || !title || !description || !location) {
    return res.status(400).json({
      message: 'Please provide all required report details'
    });
  }

  const sql = `
    INSERT INTO reports
    (firebase_uid, title, description, location, status)
    VALUES (?, ?, ?, ?, ?)
  `;

  db.query(
    sql,
    [firebase_uid, title, description, location, 'Pending'],
    (error, result) => {
      if (error) {
        return res.status(500).json({ error: error.message });
      }

      res.status(201).json({
        message: 'Report submitted successfully',
        reportId: result.insertId
      });
    }
  );
});

// 4. Update report status
router.put('/:id/status', (req, res) => {
  const { status } = req.body;
  const { id } = req.params;

  if (!status) {
    return res.status(400).json({
      message: 'Status is required'
    });
  }

  const sql = 'UPDATE reports SET status = ? WHERE id = ?';

  db.query(sql, [status, id], (error, result) => {
    if (error) {
      return res.status(500).json({ error: error.message });
    }

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'Report not found' });
    }

    res.json({ message: 'Report status updated successfully' });
  });
});

module.exports = router;
