const orderService = require("../services/order.service");

// GET: Lấy danh sách đơn hàng
const getOrders = async (req, res) => {
  try {
    const result = await orderService.getOrders(req.query);

    return res.status(200).json({
      success: true,
      message: "Lấy danh sách đơn hàng thành công.",
      data: result,
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

// GET: Xem chi tiết đơn hàng
const getOrderById = async (req, res) => {
  try {
    const order = await orderService.getOrderById(req.params.id);

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin đơn hàng thành công.",
      data: order,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

module.exports = {
  getOrders,
  getOrderById,
};
