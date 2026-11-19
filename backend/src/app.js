const express = require("express");
const cors = require("cors");

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// API kiểm tra server
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "GrabLike Backend API is running!",
  });
});

// API kiểm tra trạng thái
app.get("/api/health", (req, res) => {
  res.json({
    success: true,
    message: "Server is healthy",
    timestamp: new Date(),
  });
});

module.exports = app;
