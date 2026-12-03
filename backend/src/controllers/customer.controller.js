const customerService = require("../services/customer.service");

/**
 * Lấy danh sách khách hàng
 */
const getCustomers = async (req, res) => {
  try {
    const result = await customerService.getCustomers(req.query);

    return res.status(200).json({
      success: true,
      message: "Lấy danh sách khách hàng thành công.",
      data: result,
    });
  } catch (error) {
    console.error("Get customers error:", error.message);

    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

/**
 * Xem chi tiết khách hàng
 */
const getCustomerById = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await customerService.getCustomerById(id);

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin chi tiết khách hàng thành công.",
      data: {
        customer: result,
      },
    });
  } catch (error) {
    console.error("Get customer detail error:", error.message);

    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

/**
 * Khóa tài khoản khách hàng
 */
const lockCustomer = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await customerService.lockCustomer(id);

    return res.status(200).json({
      success: true,
      message: "Khóa tài khoản khách hàng thành công.",
      data: {
        customer: result,
      },
    });
  } catch (error) {
    console.error("Lock customer error:", error.message);

    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

/**
 * Mở khóa tài khoản khách hàng
 */
const unlockCustomer = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await customerService.unlockCustomer(id);

    return res.status(200).json({
      success: true,
      message: "Mở khóa tài khoản khách hàng thành công.",
      data: {
        customer: result,
      },
    });
  } catch (error) {
    console.error("Unlock customer error:", error.message);

    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

module.exports = {
  getCustomers,
  getCustomerById,
  lockCustomer,
  unlockCustomer,
};
