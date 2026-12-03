const express = require("express");
const router = express.Router();

const customerController = require("../controllers/customer.controller");
const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");

// Tất cả API trong route này chỉ dành cho Admin
router.use(authenticateToken, authorizeRoles("ADMIN"));

// Lấy danh sách khách hàng
router.get("/", customerController.getCustomers);

// Khóa tài khoản khách hàng
router.patch("/:id/lock", customerController.lockCustomer);

// Mở khóa tài khoản khách hàng
router.patch("/:id/unlock", customerController.unlockCustomer);

// Xem chi tiết khách hàng
router.get("/:id", customerController.getCustomerById);

module.exports = router;
