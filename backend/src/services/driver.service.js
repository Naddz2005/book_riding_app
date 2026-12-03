const driverRepository = require("../repositories/driver.repository");

// Lấy danh sách tài xế
const getDrivers = async (query) => {
  const { keyword, status, page = 1, limit = 10 } = query;

  // Kiểm tra trạng thái hồ sơ
  const allowedStatuses = ["PENDING", "APPROVED", "REJECTED", "SUSPENDED"];

  if (status && !allowedStatuses.includes(status)) {
    throw new Error("Trạng thái hồ sơ tài xế không hợp lệ.");
  }

  // Kiểm tra số trang
  const parsedPage = Number(page);

  if (!Number.isInteger(parsedPage) || parsedPage < 1) {
    throw new Error("Số trang không hợp lệ.");
  }

  // Kiểm tra số lượng bản ghi mỗi trang
  const parsedLimit = Number(limit);

  if (!Number.isInteger(parsedLimit) || parsedLimit < 1 || parsedLimit > 100) {
    throw new Error("Số lượng bản ghi mỗi trang phải từ 1 đến 100.");
  }

  // Tính OFFSET
  const offset = (parsedPage - 1) * parsedLimit;

  // Gọi Repository
  const result = await driverRepository.getDrivers({
    keyword: keyword?.trim() || "",
    status,
    limit: parsedLimit,
    offset,
  });

  // Tính thông tin phân trang
  const totalPages = Math.ceil(result.total / parsedLimit);

  return {
    pagination: {
      total: result.total,
      page: parsedPage,
      limit: parsedLimit,
      total_pages: totalPages,
    },
    drivers: result.drivers,
  };
};

// Lấy thông tin chi tiết tài xế
const getDriverById = async (driverId) => {
  const parsedId = Number(driverId);

  // Kiểm tra ID tài xế
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID tài xế không hợp lệ.");
  }

  // Gọi Repository
  const driver = await driverRepository.getDriverById(parsedId);

  // Kiểm tra tài xế tồn tại
  if (!driver) {
    throw new Error("Không tìm thấy tài xế.");
  }

  return driver;
};

/**
 * Duyệt hoặc từ chối hồ sơ tài xế
 */
const updateDriverApplicationStatus = async (driverId, status) => {
  const parsedId = Number(driverId);

  // Kiểm tra ID tài xế
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID tài xế không hợp lệ.");
  }

  // Chỉ chấp nhận APPROVED hoặc REJECTED
  const allowedStatuses = ["APPROVED", "REJECTED"];

  if (!allowedStatuses.includes(status)) {
    throw new Error("Trạng thái hồ sơ không hợp lệ.");
  }

  // Cập nhật trạng thái hồ sơ
  const driver = await driverRepository.updateDriverApplicationStatus(
    parsedId,
    status
  );

  // Không tìm thấy hồ sơ đang chờ duyệt
  if (!driver) {
    throw new Error(
      "Không tìm thấy hồ sơ đang chờ duyệt hoặc hồ sơ đã được xử lý."
    );
  }

  return driver;
};

/**
 * Tạm khóa tài xế
 */
const suspendDriver = async (driverId) => {
  const parsedId = Number(driverId);

  // Kiểm tra ID tài xế
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID tài xế không hợp lệ.");
  }

  // Thực hiện tạm khóa
  const driver = await driverRepository.suspendDriver(parsedId);

  if (!driver) {
    throw new Error(
      "Không tìm thấy tài xế hoặc tài xế không ở trạng thái APPROVED."
    );
  }

  return driver;
};

/**
 * Mở khóa tài xế
 */
const unsuspendDriver = async (driverId) => {
  const parsedId = Number(driverId);

  // Kiểm tra ID tài xế
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID tài xế không hợp lệ.");
  }

  // Thực hiện mở khóa
  const driver = await driverRepository.unsuspendDriver(parsedId);

  if (!driver) {
    throw new Error(
      "Không tìm thấy tài xế hoặc tài xế không ở trạng thái SUSPENDED."
    );
  }

  return driver;
};

module.exports = {
  getDrivers,
  getDriverById,
  updateDriverApplicationStatus,
  suspendDriver,
  unsuspendDriver,
};
