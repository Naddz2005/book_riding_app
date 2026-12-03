const express = require("express");
const router = express.Router();

const orderController = require("../controllers/order.controller");
const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");

// Tất cả API chỉ dành cho Admin
router.use(authenticateToken, authorizeRoles("ADMIN"));

// Lấy danh sách đơn hàng
router.get("/", orderController.getOrders);

// Xem chi tiết đơn hàng
router.get("/:id", orderController.getOrderById);

module.exports = router;
