
const mysql = require('mysql2');

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: '1234',
  database: 'resq_db',
  allowPublicKeyRetrieval: true
});

db.connect((error) => {
  if (error) {
    console.error('MySQL connection failed:', error.message);
  } else {
    console.log('Connected to ResQ MySQL database!');
  }
});

module.exports = db;
