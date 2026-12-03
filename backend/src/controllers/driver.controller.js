const driverService = require("../services/driver.service");

// Lấy danh sách tài xế
const getDrivers = async (req, res) => {
  try {
    const result = await driverService.getDrivers(req.query);

    return res.status(200).json({
      success: true,
      message: "Lấy danh sách tài xế thành công.",
      data: result,
    });
  } catch (error) {
    console.error("Get drivers error:", error.message);

    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

// Xem chi tiết tài xế
const getDriverById = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await driverService.getDriverById(id);

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin chi tiết tài xế thành công.",
      data: {
        driver: result,
      },
    });
  } catch (error) {
    console.error("Get driver detail error:", error.message);

    let statusCode = 400;

    if (error.message === "Không tìm thấy tài xế.") {
      statusCode = 404;
    }

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

/**
 * Duyệt hồ sơ tài xế
 */
const approveDriver = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await driverService.updateDriverApplicationStatus(
      id,
      "APPROVED"
    );

    return res.status(200).json({
      success: true,
      message: "Duyệt hồ sơ tài xế thành công.",
      data: {
        driver: result,
      },
    });
  } catch (error) {
    console.error("Approve driver error:", error.message);

    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

/**
 * Từ chối hồ sơ tài xế
 */
const rejectDriver = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await driverService.updateDriverApplicationStatus(
      id,
      "REJECTED"
    );

    return res.status(200).json({
      success: true,
      message: "Từ chối hồ sơ tài xế thành công.",
      data: {
        driver: result,
      },
    });
  } catch (error) {
    console.error("Reject driver error:", error.message);

    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

/**
 * Tạm khóa tài xế
 */
const suspendDriver = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await driverService.suspendDriver(id);

    return res.status(200).json({
      success: true,
      message: "Tạm khóa tài xế thành công.",
      data: {
        driver: result,
      },
    });
  } catch (error) {
    console.error("Suspend driver error:", error.message);

    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

/**
 * Mở khóa tài xế
 */
const unsuspendDriver = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await driverService.unsuspendDriver(id);

    return res.status(200).json({
      success: true,
      message: "Mở khóa tài xế thành công.",
      data: {
        driver: result,
      },
    });
  } catch (error) {
    console.error("Unsuspend driver error:", error.message);

    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

module.exports = {
  getDrivers,
  getDriverById,
  approveDriver,
  rejectDriver,
  suspendDriver,
  unsuspendDriver,
};
