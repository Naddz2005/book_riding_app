const { Pool } = require("pg");

// Khởi tạo connection pool
const pool = new Pool({
  // Pool: quan li nhieu ket noi den PostgreSQL, trach mo ket noi moi moi truy van
  host: process.env.DB_HOST || "localhost",
  port: Number(process.env.DB_PORT) || 5432,
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,

  max: 10,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 5000,
});

// Kiểm tra kết nối PostgreSQL
const testConnection = async () => { // Kiem tra backend co truy cap duoc db ko
  try {
    // pool.query(): thuc hien SQL
    const result = await pool.query(`
            SELECT
                current_database() AS database_name,
                current_user AS username,
                NOW() AS server_time
        `);

    console.log("Kết nối PostgreSQL thành công!");
    console.log("Database:", result.rows[0].database_name);
    console.log("User:", result.rows[0].username);
    console.log("Server time:", result.rows[0].server_time);
  } catch (error) {
    console.error("Lỗi kết nối PostgreSQL:", error.message);
    throw error;
  }
};

module.exports = {
  pool,
  testConnection,
};
