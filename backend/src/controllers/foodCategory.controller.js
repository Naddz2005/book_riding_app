const foodCategoryService = require("../services/foodCategory.service");

// GET: Lấy danh sách danh mục
const getCategories = async (req, res) => {
  try {
    const result = await foodCategoryService.getCategories(req.query);

    const page = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;

    return res.status(200).json({
      success: true,
      message: "Lấy danh sách danh mục thành công",
      data: result.categories,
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

// GET: Lấy chi tiết danh mục
const getCategoryById = async (req, res) => {
  try {
    const category = await foodCategoryService.getCategoryById(req.params.id);

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin danh mục thành công",
      data: category,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// POST: Thêm danh mục
const createCategory = async (req, res) => {
  try {
    const category = await foodCategoryService.createCategory(req.body);

    return res.status(201).json({
      success: true,
      message: "Thêm danh mục thành công",
      data: category,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// PUT: Cập nhật danh mục
const updateCategory = async (req, res) => {
  try {
    const category = await foodCategoryService.updateCategory(
      req.params.id,
      req.body
    );

    return res.status(200).json({
      success: true,
      message: "Cập nhật danh mục thành công",
      data: category,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// DELETE: Xóa danh mục
const deleteCategory = async (req, res) => {
  try {
    const category = await foodCategoryService.deleteCategory(req.params.id);

    return res.status(200).json({
      success: true,
      message: "Xóa danh mục thành công",
      data: category,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// PATCH: Bật/tắt trạng thái danh mục
const updateCategoryStatus = async (req, res) => {
  try {
    const { status } = req.body;

    const category = await foodCategoryService.updateCategoryStatus(
      req.params.id,
      status
    );

    return res.status(200).json({
      success: true,
      message: "Cập nhật trạng thái danh mục thành công",
      data: category,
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
  getCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
  updateCategoryStatus,
};
