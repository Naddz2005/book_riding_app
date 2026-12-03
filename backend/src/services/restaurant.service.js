const restaurantRepository = require("../repositories/restaurant.repository");

const VALID_STATUSES = ["OPEN", "CLOSED", "INACTIVE"];

// Lấy danh sách nhà hàng
const getRestaurants = async (query) => {
  const { keyword, status, page = 1, limit = 10 } = query;

  // Kiểm tra trạng thái lọc
  if (status && !VALID_STATUSES.includes(status)) {
    throw new Error("Trạng thái nhà hàng không hợp lệ");
  }

  // Kiểm tra page
  const parsedPage = Number(page);

  if (!Number.isInteger(parsedPage) || parsedPage < 1) {
    throw new Error("Số trang phải là số nguyên lớn hơn 0");
  }

  // Kiểm tra limit
  const parsedLimit = Number(limit);

  if (!Number.isInteger(parsedLimit) || parsedLimit < 1 || parsedLimit > 100) {
    throw new Error("Limit phải nằm trong khoảng từ 1 đến 100");
  }

  const offset = (parsedPage - 1) * parsedLimit;

  return await restaurantRepository.getRestaurants({
    keyword: keyword?.trim() || "",
    status,
    limit: parsedLimit,
    offset,
  });
};

// Lấy chi tiết nhà hàng
const getRestaurantById = async (restaurantId) => {
  const id = Number(restaurantId);

  if (!Number.isSafeInteger(id) || id <= 0) {
    throw new Error("ID nhà hàng không hợp lệ");
  }

  const restaurant = await restaurantRepository.getRestaurantById(id);

  if (!restaurant) {
    throw new Error("Không tìm thấy nhà hàng");
  }

  return restaurant;
};

// Cập nhật trạng thái nhà hàng
const updateRestaurantStatus = async (restaurantId, status) => {
  const id = Number(restaurantId);

  if (!Number.isSafeInteger(id) || id <= 0) {
    throw new Error("ID nhà hàng không hợp lệ");
  }

  if (!VALID_STATUSES.includes(status)) {
    throw new Error("Trạng thái nhà hàng không hợp lệ");
  }

  const restaurant = await restaurantRepository.getRestaurantById(id);

  if (!restaurant) {
    throw new Error("Không tìm thấy nhà hàng");
  }

  if (restaurant.trang_thai === status) {
    throw new Error("Nhà hàng hiện đã ở trạng thái này");
  }

  return await restaurantRepository.updateRestaurantStatus(id, status);
};

module.exports = {
  getRestaurants,
  getRestaurantById,
  updateRestaurantStatus,
};
