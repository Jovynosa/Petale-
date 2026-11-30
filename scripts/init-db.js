require('dotenv').config();
const fs = require('node:fs');
const path = require('node:path');
const mysql = require('mysql2/promise');

async function main() {
  const connection = await mysql.createConnection({
    host: process.env.DB_HOST || process.env.MYSQLHOST || '127.0.0.1',
    port: Number(process.env.DB_PORT || process.env.MYSQLPORT || 3306),
    user: process.env.DB_USER || process.env.MYSQLUSER || 'root',
    password: process.env.DB_PASSWORD || process.env.MYSQLPASSWORD || '',
    database: process.env.DB_NAME || process.env.MYSQLDATABASE || 'petale',
    multipleStatements: true
  });

  try {
    const schemaPath = path.join(__dirname, '..', 'database.sql');
    const schema = fs.readFileSync(schemaPath, 'utf8')
      .replace(/^\s*CREATE DATABASE IF NOT EXISTS petale[^;]*;\s*/i, '')
      .replace(/^\s*USE petale\s*;\s*/i, '');
    await connection.query(schema);
    console.log('Petalé database tables and starter catalog are ready.');
  } finally {
    await connection.end();
  }
}

main().catch(error => {
  console.error('Petalé database initialization failed:', error.message);
  process.exitCode = 1;
});
