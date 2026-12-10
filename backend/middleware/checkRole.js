
const db = require('../config/db');

function checkRole(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user || !req.user.uid) {
      return res.status(401).json({
        message: 'Please log in first'
      });
    }

    const sql = 'SELECT role FROM users WHERE firebase_uid = ?';

    db.query(sql, [req.user.uid], (error, results) => {
      if (error) {
        return res.status(500).json({
          message: 'Unable to check user role'
        });
      }

      if (results.length === 0) {
        return res.status(403).json({
          message: 'User profile not found'
        });
      }

      const userRole = results[0].role;

      if (!allowedRoles.includes(userRole)) {
        return res.status(403).json({
          message: 'You do not have permission to perform this action'
        });
      }

      req.user.role = userRole;
      next();
    });
  };
}

module.exports = checkRole;
