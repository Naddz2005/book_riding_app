const dashboardService = require("../services/dashboard.service");

// GET /api/admin/dashboard/overview
const getOverview = async (req, res) => {
  try {
    const data = await dashboardService.getOverview();

    return res.status(200).json({
      success: true,
      message: "Lấy dữ liệu Dashboard thành công.",
      data,
    });
  } catch (error) {
    console.error("Dashboard overview error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Không thể lấy dữ liệu Dashboard.",
    });
  }
};

module.exports = {
  getOverview,
};
