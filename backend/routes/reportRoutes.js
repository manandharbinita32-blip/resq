
const express = require('express');
const multer = require('multer');
const router = express.Router();

const db = require('../config/db');
const cloudinary = require('../config/cloudinary');
const verifyToken = require('../middleware/verifyToken');
const checkRole = require('../middleware/checkRole');

const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024
  }
});

function uploadToCloudinary(file) {
  return new Promise((resolve, reject) => {
    const stream = cloudinary.uploader.upload_stream(
      {
        folder: 'resq/reports',
        resource_type: 'image'
      },
      (error, result) => {
        if (error) return reject(error);
        resolve(result);
      }
    );

    stream.end(file.buffer);
  });
}

// Get reports for the logged-in user
router.get('/my', verifyToken, (req, res) => {
  const sql = `
    SELECT * FROM reports
    WHERE firebase_uid = ?
    ORDER BY created_at DESC
  `;

  db.query(sql, [req.user.uid], (error, results) => {
    if (error) {
      return res.status(500).json({
        message: 'Unable to load your reports'
      });
    }

    res.json(results);
  });
});

// Get all reports (admin only)
router.get(
  '/',
  verifyToken,
  checkRole('admin'),
  (req, res) => {
    db.query(
      'SELECT * FROM reports ORDER BY created_at DESC',
      (error, results) => {
        if (error) {
          return res.status(500).json({
            message: 'Unable to load reports'
          });
        }

        res.json(results);
      }
    );
  }
);

// Submit an animal report
router.post(
  '/',
  verifyToken,
  upload.single('image'),
  async (req, res) => {
    try {
      const {
        animal_type,
        animal_condition,
        location,
        description
      } = req.body;

      if (
        !animal_type ||
        !animal_condition ||
        !location ||
        !description ||
        !req.file
      ) {
        return res.status(400).json({
          message: 'Please provide all report details and an animal photo'
        });
      }

      const imageResult = await uploadToCloudinary(req.file);

      const title = `${animal_type} Rescue Report`;

      const sql = `
        INSERT INTO reports
        (
          firebase_uid,
          title,
          description,
          location,
          status,
          animal_type,
          animal_condition,
          image_url
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
      `;

      db.query(
        sql,
        [
          req.user.uid,
          title,
          description,
          location,
          'Reported',
          animal_type,
          animal_condition,
          imageResult.secure_url
        ],
        (error, result) => {
          if (error) {
            console.error('Report database error:', error.message);

            return res.status(500).json({
              message: 'Unable to save report'
            });
          }

          res.status(201).json({
            message: 'Report submitted successfully',
            reportId: result.insertId,
            imageUrl: imageResult.secure_url
          });
        }
      );
    } catch (error) {
      console.error('Report submission error:', error.message);

      res.status(500).json({
        message: 'Unable to upload report photo'
      });
    }
  }
);

// Update report status (admin only)
router.put(
  '/:id/status',
  verifyToken,
  checkRole('admin'),
  (req, res) => {
    const { status } = req.body;
    const { id } = req.params;

    const allowedStatuses = [
      'Reported',
      'Assigned',
      'On the Way',
      'Rescued',
      'Treatment',
      'Recovered'
    ];

    if (!allowedStatuses.includes(status)) {
      return res.status(400).json({
        message: 'Invalid report status'
      });
    }

    db.query(
      'UPDATE reports SET status = ? WHERE id = ?',
      [status, id],
      (error, result) => {
        if (error) {
          return res.status(500).json({
            message: 'Unable to update report status'
          });
        }

        if (result.affectedRows === 0) {
          return res.status(404).json({
            message: 'Report not found'
          });
        }

        res.json({
          message: 'Report status updated successfully'
        });
      }
    );
  }
);

module.exports = router;
