const express = require("express");

const router = express.Router();

const dashboardController = require("../controllers/dashboard.controller");

const { authenticateToken } = require("../middlewares/auth.middleware");

const { authorizeRoles } = require("../middlewares/role.middleware");

// Tất cả API Dashboard đều yêu cầu quyền ADMIN
router.use(authenticateToken, authorizeRoles("ADMIN"));

// GET /api/admin/dashboard/overview
router.get("/overview", dashboardController.getOverview);

module.exports = router;
