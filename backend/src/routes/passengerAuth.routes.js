const express = require("express");

const passengerAuthController = require("../controllers/passengerAuth.controller");

const { authenticateToken } = require("../middlewares/auth.middleware");

const { authorizeRoles } = require("../middlewares/role.middleware");

const router = express.Router();

// Đăng ký
router.post("/register", passengerAuthController.register);

// Đăng nhập
router.post("/login", passengerAuthController.login);

// Lấy thông tin Passenger hiện tại
router.get(
  "/me",
  authenticateToken,
  authorizeRoles("PASSENGER"),
  passengerAuthController.getMe
);

// Cập nhật thông tin Passenger hiện tại
router.put(
  "/me",
  authenticateToken,
  authorizeRoles("PASSENGER"),
  passengerAuthController.updateMe
);

module.exports = router;
