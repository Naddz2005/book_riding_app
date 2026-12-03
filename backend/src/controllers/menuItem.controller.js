const menuItemService = require("../services/menuItem.service");

// GET: Lấy danh sách món ăn
const getMenuItems = async (req, res) => {
  try {
    const result = await menuItemService.getMenuItems(req.query);

    const page = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;

    return res.status(200).json({
      success: true,
      message: "Lấy danh sách món ăn thành công",
      data: result.menuItems,
      pagination: {
        total: result.total,
        page,
        limit,
        totalPages: Math.ceil(result.total / limit),
      },
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

// GET: Lấy chi tiết món ăn
const getMenuItemById = async (req, res) => {
  try {
    const menuItem = await menuItemService.getMenuItemById(req.params.id);

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin món ăn thành công",
      data: menuItem,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// POST: Thêm món ăn
const createMenuItem = async (req, res) => {
  try {
    const menuItem = await menuItemService.createMenuItem(req.body);

    return res.status(201).json({
      success: true,
      message: "Thêm món ăn thành công",
      data: menuItem,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// PUT: Cập nhật món ăn
const updateMenuItem = async (req, res) => {
  try {
    const menuItem = await menuItemService.updateMenuItem(
      req.params.id,
      req.body
    );

    return res.status(200).json({
      success: true,
      message: "Cập nhật món ăn thành công",
      data: menuItem,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// DELETE: Xóa món ăn
const deleteMenuItem = async (req, res) => {
  try {
    const menuItem = await menuItemService.deleteMenuItem(req.params.id);

    return res.status(200).json({
      success: true,
      message: "Xóa món ăn thành công",
      data: menuItem,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// PATCH: Bật/tắt trạng thái kinh doanh
const updateMenuItemStatus = async (req, res) => {
  try {
    const { status } = req.body;

    const menuItem = await menuItemService.updateMenuItemStatus(
      req.params.id,
      status
    );

    return res.status(200).json({
      success: true,
      message: "Cập nhật trạng thái kinh doanh thành công",
      data: menuItem,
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
  getMenuItems,
  getMenuItemById,
  createMenuItem,
  updateMenuItem,
  deleteMenuItem,
  updateMenuItemStatus,
};
