const express = require("express");
const router = express.Router();

const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");
const foodCategoryController = require("../controllers/foodCategory.controller");

// Yêu cầu đăng nhập và quyền Admin
router.use(authenticateToken);
router.use(authorizeRoles("ADMIN"));

// GET: Danh sách danh mục
router.get("/", foodCategoryController.getCategories);

// GET: Chi tiết danh mục
router.get("/:id", foodCategoryController.getCategoryById);

// POST: Thêm danh mục
router.post("/", foodCategoryController.createCategory);

// PUT: Cập nhật danh mục
router.put("/:id", foodCategoryController.updateCategory);

// DELETE: Xóa danh mục
router.delete("/:id", foodCategoryController.deleteCategory);

// PATCH: Bật/tắt trạng thái
router.patch("/:id/status", foodCategoryController.updateCategoryStatus);

module.exports = router;
