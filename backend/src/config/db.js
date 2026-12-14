const { Pool } = require("pg");

// Khởi tạo connection pool
const pool = new Pool({
  host: process.env.DB_HOST || "localhost",
  port: Number(process.env.DB_PORT) || 5432,
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,

  // SSL cho kết nối Supabase
  ssl: process.env.DB_SSL === "true" ? { rejectUnauthorized: false } : false,

  // Pool configuration
  max: 10,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 10000,
});

// Kiểm tra kết nối PostgreSQL
const testConnection = async () => {
  try {
    const result = await pool.query(`
      SELECT
        current_database() AS database_name,
        current_user AS username,
        NOW() AS server_time,
        version() AS database_version
    `);

    console.log("Kết nối PostgreSQL thành công!");
    console.log("Database:", result.rows[0].database_name);
    console.log("User:", result.rows[0].username);
    console.log("Server time:", result.rows[0].server_time);
    console.log("Database version:", result.rows[0].database_version);
  } catch (error) {
    console.error("Lỗi kết nối PostgreSQL:", error.message);
    throw error;
  }
};

module.exports = {
  pool,
  testConnection,
};
