const restaurantService = require("../services/restaurant.service");

// GET: Lấy danh sách nhà hàng
const getRestaurants = async (req, res) => {
  try {
    const result = await restaurantService.getRestaurants(req.query);

    return res.status(200).json({
      success: true,
      message: "Lấy danh sách nhà hàng thành công",
      data: result.restaurants,
      pagination: {
        total: result.total,
        page: Number(req.query.page) || 1,
        limit: Number(req.query.limit) || 10,
        totalPages: Math.ceil(result.total / (Number(req.query.limit) || 10)),
      },
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

// GET: Lấy chi tiết nhà hàng
const getRestaurantById = async (req, res) => {
  try {
    const restaurant = await restaurantService.getRestaurantById(req.params.id);

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin nhà hàng thành công",
      data: restaurant,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// PATCH: Cập nhật trạng thái nhà hàng
const updateRestaurantStatus = async (req, res) => {
  try {
    const { status } = req.body;

    const restaurant = await restaurantService.updateRestaurantStatus(
      req.params.id,
      status
    );

    return res.status(200).json({
      success: true,
      message: "Cập nhật trạng thái nhà hàng thành công",
      data: restaurant,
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
  getRestaurants,
  getRestaurantById,
  updateRestaurantStatus,
};
