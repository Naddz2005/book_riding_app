const express = require("express");
const router = express.Router();

const driverController = require("../controllers/driver.controller");
const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");

// Tất cả API trong route này chỉ dành cho Admin
router.use(authenticateToken, authorizeRoles("ADMIN"));

// Lấy danh sách tài xế
router.get("/", driverController.getDrivers);

// Duyệt hồ sơ tài xế
router.patch("/:id/approve", driverController.approveDriver);

// Từ chối hồ sơ tài xế
router.patch("/:id/reject", driverController.rejectDriver);

// Tạm khóa tài xế
router.patch("/:id/suspend", driverController.suspendDriver);

// Mở khóa tài xế
router.patch("/:id/unsuspend", driverController.unsuspendDriver);

// Xem chi tiết tài xế
router.get("/:id", driverController.getDriverById);

module.exports = router;
