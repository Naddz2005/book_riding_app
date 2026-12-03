const express = require("express");
const router = express.Router();

const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");
const menuItemController = require("../controllers/menuItem.controller");

// Yêu cầu đăng nhập và quyền Admin
router.use(authenticateToken);
router.use(authorizeRoles("ADMIN"));

// GET: Danh sách món ăn
router.get("/", menuItemController.getMenuItems);

// GET: Chi tiết món ăn
router.get("/:id", menuItemController.getMenuItemById);

// POST: Thêm món ăn
router.post("/", menuItemController.createMenuItem);

// PUT: Cập nhật món ăn
router.put("/:id", menuItemController.updateMenuItem);

// DELETE: Xóa món ăn
router.delete("/:id", menuItemController.deleteMenuItem);

// PATCH: Bật/tắt trạng thái kinh doanh
router.patch("/:id/status", menuItemController.updateMenuItemStatus);

module.exports = router;
