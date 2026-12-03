const orderRepository = require("../repositories/order.repository");

// Các mã dịch vụ hợp lệ
const VALID_SERVICE_CODES = ["BIKE", "CAR", "FOOD", "EXPRESS"];

// Lấy danh sách đơn hàng
const getOrders = async (query) => {
  const keyword = typeof query.keyword === "string" ? query.keyword.trim() : "";

  let status;

  if (query.status !== undefined && query.status !== "") {
    if (typeof query.status !== "string" || query.status.trim().length === 0) {
      throw new Error("Trạng thái đơn hàng không hợp lệ.");
    }

    status = query.status.trim().toUpperCase();
  }

  let serviceCode;

  if (query.serviceCode !== undefined && query.serviceCode !== "") {
    if (typeof query.serviceCode !== "string") {
      throw new Error("Loại dịch vụ không hợp lệ.");
    }

    serviceCode = query.serviceCode.trim().toUpperCase();

    if (!VALID_SERVICE_CODES.includes(serviceCode)) {
      throw new Error("Loại dịch vụ không được hỗ trợ.");
    }
  }

  // Kiểm tra phân trang
  const page = Number(query.page) || 1;
  const limit = Number(query.limit) || 10;

  if (!Number.isInteger(page) || page < 1) {
    throw new Error("Số trang phải là số nguyên dương.");
  }

  if (!Number.isInteger(limit) || limit < 1 || limit > 100) {
    throw new Error("Số lượng đơn hàng mỗi trang phải từ 1 đến 100.");
  }

  const offset = (page - 1) * limit;

  const result = await orderRepository.getOrders({
    keyword,
    status,
    serviceCode,
    limit,
    offset,
  });

  return {
    total: result.total,
    page,
    limit,
    total_pages: Math.ceil(result.total / limit),
    orders: result.orders,
  };
};

// Xem chi tiết đơn hàng
const getOrderById = async (orderId) => {
  const id = Number(orderId);

  if (!Number.isSafeInteger(id) || id <= 0) {
    throw new Error("ID đơn hàng không hợp lệ.");
  }

  const order = await orderRepository.getOrderById(id);

  if (!order) {
    throw new Error("Không tìm thấy đơn hàng.");
  }

  return order;
};

module.exports = {
  getOrders,
  getOrderById,
};
