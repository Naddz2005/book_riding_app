const express = require("express");
const router = express.Router();

const adminProfileController = require("../controllers/adminProfile.controller");
const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");

// Tất cả API trong route này chỉ dành cho Admin
router.use(authenticateToken, authorizeRoles("ADMIN"));

// Cập nhật thông tin cá nhân Admin
router.patch("/", adminProfileController.updateAdminProfile);
// Đổi mật khẩu Admin
router.patch("/change-password", adminProfileController.changeAdminPassword);
module.exports = router;
