const http = require('http');
const { Client } = require('pg');

const PORT = 8080;

const db = new Client({
  host: process.env.DB_HOST || 'postgres',
  port: 5432,
  user: process.env.DB_USER || 'ecommerce_user',
  password: process.env.DB_PASSWORD || 'ecommerce_password',
  database: process.env.DB_NAME || 'ecommerce_db',
});

async function connectDatabase() {
  try {
    await db.connect();
    console.log('Successfully connected to PostgreSQL using hostname: postgres');

    await db.query(`
      CREATE TABLE IF NOT EXISTS devops_check (
        id SERIAL PRIMARY KEY,
        message TEXT NOT NULL
      )
    `);

    await db.query(
      'INSERT INTO devops_check (message) VALUES ($1)',
      ['Docker Compose database connection successful']
    );

    console.log('Database test completed successfully');
  } catch (error) {
    console.error('Database connection failed:', error.message);
    process.exit(1);
  }
}

const server = http.createServer(async (req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });

    res.end(
      JSON.stringify({
        status: 'OK',
        database: 'connected',
        databaseHost: process.env.DB_HOST || 'postgres',
      })
    );

    return;
  }

  res.writeHead(200, { 'Content-Type': 'application/json' });

  res.end(
    JSON.stringify({
      message: 'E-Commerce DevOps Backend is running',
    })
  );
});

connectDatabase().then(() => {
  server.listen(PORT, '0.0.0.0', () => {
    console.log(`Backend API running on port ${PORT}`);
  });
});