const express = require('express');
const cors = require('cors');
const mysql = require('mysql2');

const app = express();
const PORT = 3000;

app.use(cors());

// 🛜 MySQL Connection
const db = mysql.createConnection({
    host: 'localhost',
    user: 'user',
    password: 'pass',
    database: 'teesan',
});

db.connect(err => {
    if (err) {
        console.error('MySQL connection error:', err);
        return;
    }
    console.log('Connected to MySQL');
});

// 🚀 API Endpoint
app.get('/api/stores', (req, res) => {
    db.query(
        'SELECT id, store_name, store_owner_name, store_number, store_email FROM stores',
        (err, results) => {
            if (err) {
                return res.status(500).json({ error: 'Failed to query database' });
            }
            res.json(results);
        }
    );
});



app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server running on port ${PORT}`);
});