const express = require("express");
const router = express.Router();

const restaurantController = require("../controllers/restaurant.controller");
const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");

// Tất cả API yêu cầu đăng nhập và quyền Admin
router.use(authenticateToken);
router.use(authorizeRoles("ADMIN"));

// Lấy danh sách nhà hàng
router.get("/", restaurantController.getRestaurants);

// Lấy chi tiết nhà hàng
router.get("/:id", restaurantController.getRestaurantById);

// Cập nhật trạng thái nhà hàng
router.patch("/:id/status", restaurantController.updateRestaurantStatus);

module.exports = router;
