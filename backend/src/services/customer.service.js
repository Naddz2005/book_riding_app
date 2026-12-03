const customerRepository = require("../repositories/customer.repository");

/**
 * Lấy danh sách khách hàng
 */
const getCustomers = async (query) => {
  const { keyword, status } = query;

  // Kiểm tra trạng thái tài khoản
  const allowedStatuses = ["ACTIVE", "LOCKED"];

  if (status && !allowedStatuses.includes(status)) {
    throw new Error("Trạng thái tài khoản không hợp lệ.");
  }

  // Kiểm tra số trang
  const page = Number(query.page) || 1;

  if (!Number.isInteger(page) || page <= 0) {
    throw new Error("Số trang không hợp lệ.");
  }

  // Kiểm tra giới hạn số lượng mỗi trang
  const limit = Number(query.limit) || 10;

  if (!Number.isInteger(limit) || limit <= 0 || limit > 100) {
    throw new Error("Giới hạn số lượng không hợp lệ.");
  }

  const offset = (page - 1) * limit;

  const result = await customerRepository.getCustomers({
    keyword,
    status,
    limit,
    offset,
  });

  return {
    total: result.total,
    page,
    limit,
    total_pages: Math.ceil(result.total / limit),
    customers: result.customers,
  };
};

/**
 * Xem chi tiết khách hàng
 */
const getCustomerById = async (customerId) => {
  const parsedId = Number(customerId);

  // Kiểm tra ID khách hàng
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID khách hàng không hợp lệ.");
  }

  const customer = await customerRepository.getCustomerById(parsedId);

  if (!customer) {
    throw new Error("Không tìm thấy khách hàng.");
  }

  return customer;
};

/**
 * Khóa tài khoản khách hàng
 */
const lockCustomer = async (customerId) => {
  const parsedId = Number(customerId);

  // Kiểm tra ID khách hàng
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID khách hàng không hợp lệ.");
  }

  const customer = await customerRepository.lockCustomer(parsedId);

  if (!customer) {
    throw new Error(
      "Không tìm thấy khách hàng hoặc tài khoản không ở trạng thái ACTIVE."
    );
  }

  return customer;
};

/**
 * Mở khóa tài khoản khách hàng
 */
const unlockCustomer = async (customerId) => {
  const parsedId = Number(customerId);

  // Kiểm tra ID khách hàng
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID khách hàng không hợp lệ.");
  }

  const customer = await customerRepository.unlockCustomer(parsedId);

  if (!customer) {
    throw new Error(
      "Không tìm thấy khách hàng hoặc tài khoản không ở trạng thái LOCKED."
    );
  }

  return customer;
};

module.exports = {
  getCustomers,
  getCustomerById,
  lockCustomer,
  unlockCustomer,
};
