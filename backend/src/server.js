require("dotenv").config();

const app = require("./app");
const { testConnection, pool } = require("./config/db");

const PORT = process.env.PORT || 3000;

const startServer = async () => {
  try {
    // Kiểm tra kết nối Database trước
    await testConnection();

    // Khởi động Express Server
    const server = app.listen(PORT, "0.0.0.0", () => {
      console.log("================================");
      console.log("Ride Booking Backend Server");
      console.log(`Server running at: http://localhost:${PORT}`);
      console.log("================================");
    });

    // Đóng kết nối an toàn khi dừng server
    const shutdown = async () => {
      console.log("Đang đóng server...");

      server.close(async () => {
        await pool.end();
        console.log("Đã đóng kết nối PostgreSQL.");
        process.exit(0);
      });
    };

    process.on("SIGINT", shutdown);
    process.on("SIGTERM", shutdown);
  } catch (error) {
    console.error("Không thể khởi động Backend:", error.message);
    await pool.end();
    process.exit(1);
  }
};

startServer();
