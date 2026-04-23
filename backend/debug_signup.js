const mysql = require('mysql2/promise');
require('dotenv').config();

async function checkSchema() {
    console.log('🔍 Debugging OTP Verification Error...');
    let connection;
    try {
        const uri = `mysql://${process.env.DB_USER}:${encodeURIComponent(process.env.DB_PASSWORD)}@${process.env.DB_HOST}:3306/${process.env.DB_NAME}?ssl=false`;
        
        connection = await mysql.createConnection(uri);
        console.log('✅ Connected to DB.');

        const tablesToCheck = ['pending_registrations', 'users', 'user_security_answers', 'nominees'];
        
        for (const table of tablesToCheck) {
            try {
                const [columns] = await connection.execute(`DESCRIBE ${table}`);
                console.log(`📑 Schema for ${table}:`, columns.map(c => `${c.Field} (${c.Type})`));
            } catch (err) {
                console.error(`❌ Error describing table ${table}:`, err.message);
            }
        }

        console.log('\n📅 Recent entries in pending_registrations:');
        const [pending] = await connection.execute('SELECT * FROM pending_registrations ORDER BY created_at DESC LIMIT 5');
        console.log(JSON.stringify(pending, null, 2));

    } catch (error) {
        console.error('❌ Debug Script Failed:', error.message);
    } finally {
        if (connection) await connection.end();
    }
}

checkSchema();
