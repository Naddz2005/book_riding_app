const express = require("express");

const router = express.Router();

const adminAuthController = require("../controllers/adminAuth.controller");

const { authenticateToken } = require("../middlewares/auth.middleware");

const { authorizeRoles } = require("../middlewares/role.middleware");

// Đăng nhập Admin
router.post("/login", adminAuthController.login);

// Lấy thông tin Admin đang đăng nhập
router.get(
  "/me",
  authenticateToken,
  authorizeRoles("ADMIN"),
  adminAuthController.getMe
);

module.exports = router;
