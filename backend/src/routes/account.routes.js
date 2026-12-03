const express = require("express");
const router = express.Router();

const accountController = require("../controllers/account.controller");
const { authenticateToken } = require("../middlewares/auth.middleware");
const { authorizeRoles } = require("../middlewares/role.middleware");

// Tất cả API trong route này chỉ dành cho Admin
router.use(authenticateToken, authorizeRoles("ADMIN"));

// Lấy danh sách tài khoản
router.get("/", accountController.getAccounts);
// Xem chi tiết tài khoản
router.get("/:id", accountController.getAccountById);
// Khóa / Mở khóa tài khoản
router.patch("/:id/status", accountController.updateAccountStatus);
module.exports = router;
