const mysql = require('mysql2/promise');

// The Final Direct Strike - No middlemen, no abstraction
let pool;

const getPool = () => {
    if (!pool) {
        pool = mysql.createPool({
            host: process.env.DB_HOST,
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
            database: process.env.DB_NAME,
            port: parseInt(process.env.DB_PORT) || 3306,
            waitForConnections: true,
            connectionLimit: 5,
            queueLimit: 0,
            connectTimeout: 30000
        });
    }
    return pool;
};

module.exports = {
    execute: async (query, params) => {
        try {
            console.log('📡 [DIRECT-STRIKE] Executing Raw-Driver Query...');
            const p = getPool();
            const [results] = await p.execute(query, params);
            return [results]; // Match the [rows] destructuring expected by the app
        } catch (err) {
            console.error('❌ DIRECT-STRIKE ERROR:', err.message);
            throw err;
        }
    },
    query: async (query, params) => {
        try {
            const p = getPool();
            const [results] = await p.query(query, params);
            return [results];
        } catch (err) {
            console.error('❌ DIRECT-STRIKE ERROR:', err.message);
            throw err;
        }
    }
};
