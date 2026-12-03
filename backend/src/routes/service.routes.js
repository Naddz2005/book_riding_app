const express = require("express");
const router = express.Router();

const serviceController = require("../controllers/service.controller");
const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");

// Tất cả API trong route này chỉ dành cho Admin
router.use(authenticateToken, authorizeRoles("ADMIN"));

// Lấy danh sách dịch vụ
router.get("/", serviceController.getServices);

// Thêm dịch vụ mới
router.post("/", serviceController.createService);

// Cập nhật thông tin dịch vụ
router.put("/:id", serviceController.updateService);

// Bật / tắt dịch vụ
router.patch("/:id/status", serviceController.updateServiceStatus);

// Xem chi tiết dịch vụ
router.get("/:id", serviceController.getServiceById);

module.exports = router;
