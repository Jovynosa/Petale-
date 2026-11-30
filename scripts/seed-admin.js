require('dotenv').config();
const bcrypt=require('bcryptjs');
const mysql=require('mysql2/promise');

async function main(){
 const email=process.env.ADMIN_EMAIL||'admin@petale.local';
 const password=process.env.ADMIN_PASSWORD;
 if(!password||password.length<12)throw new Error('Set ADMIN_PASSWORD in .env to a password with at least 12 characters before running this script.');
 const db=await mysql.createConnection({host:process.env.DB_HOST||process.env.MYSQLHOST||'127.0.0.1',port:Number(process.env.DB_PORT||process.env.MYSQLPORT||3306),user:process.env.DB_USER||process.env.MYSQLUSER||'root',password:process.env.DB_PASSWORD||process.env.MYSQLPASSWORD||'',database:process.env.DB_NAME||process.env.MYSQLDATABASE||'petale'});
 const hash=await bcrypt.hash(password,12);
 await db.execute(`INSERT INTO users(name,email,password_hash,role) VALUES(?,?,?,'admin') ON DUPLICATE KEY UPDATE name=VALUES(name),password_hash=VALUES(password_hash),role='admin'`,[process.env.ADMIN_NAME||'Petalé Shop Admin',email.toLowerCase(),hash]);
 await db.end();
 console.log(`Shop admin account ready for ${email}.`);
}
main().catch(error=>{console.error(error.message);process.exitCode=1});
