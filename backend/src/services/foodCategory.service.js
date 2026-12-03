const foodCategoryRepository = require("../repositories/foodCategory.repository");
const { pool } = require("../config/db");

const VALID_STATUSES = ["true", "false"];

// Kiểm tra ID hợp lệ
const validateId = (id, fieldName = "ID") => {
  const parsedId = Number(id);

  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error(`${fieldName} không hợp lệ`);
  }

  return parsedId;
};

// Lấy danh sách danh mục
const getCategories = async (query) => {
  const { restaurantId, keyword, status, page = 1, limit = 10 } = query;

  let parsedRestaurantId;

  if (restaurantId !== undefined && restaurantId !== "") {
    parsedRestaurantId = validateId(restaurantId, "ID nhà hàng");
  }

  // Kiểm tra trạng thái lọc
  if (status !== undefined && !VALID_STATUSES.includes(status)) {
    throw new Error("Trạng thái danh mục không hợp lệ (true/false)");
  }

  const parsedPage = Number(page);
  const parsedLimit = Number(limit);

  if (!Number.isInteger(parsedPage) || parsedPage < 1) {
    throw new Error("Số trang phải là số nguyên lớn hơn 0");
  }

  if (!Number.isInteger(parsedLimit) || parsedLimit < 1 || parsedLimit > 100) {
    throw new Error("Limit phải nằm trong khoảng từ 1 đến 100");
  }

  return await foodCategoryRepository.getCategories({
    restaurantId: parsedRestaurantId,
    keyword: keyword?.trim() || "",
    status: status === undefined ? undefined : status === "true",
    limit: parsedLimit,
    offset: (parsedPage - 1) * parsedLimit,
  });
};

// Lấy chi tiết danh mục
const getCategoryById = async (categoryId) => {
  const id = validateId(categoryId, "ID danh mục");

  const category = await foodCategoryRepository.getCategoryById(id);

  if (!category) {
    throw new Error("Không tìm thấy danh mục món ăn");
  }

  return category;
};

// Kiểm tra nhà hàng tồn tại và đang hoạt động
const validateRestaurant = async (restaurantId) => {
  const result = await pool.query(
    `
        SELECT nha_hang_id, trang_thai
        FROM nha_hang
        WHERE nha_hang_id = $1
        `,
    [restaurantId]
  );

  if (result.rows.length === 0) {
    throw new Error("Không tìm thấy nhà hàng");
  }

  if (result.rows[0].trang_thai !== "OPEN") {
    throw new Error("Chỉ có thể quản lý danh mục của nhà hàng đang mở cửa");
  }
};

// Thêm danh mục
const createCategory = async (data) => {
  const { restaurantId, name, description = null } = data;

  const parsedRestaurantId = validateId(restaurantId, "ID nhà hàng");

  if (typeof name !== "string" || !name.trim()) {
    throw new Error("Tên danh mục không được để trống");
  }

  if (name.trim().length > 100) {
    throw new Error("Tên danh mục không được vượt quá 100 ký tự");
  }

  if (description !== null && typeof description !== "string") {
    throw new Error("Mô tả danh mục không hợp lệ");
  }

  await validateRestaurant(parsedRestaurantId);

  try {
    return await foodCategoryRepository.createCategory({
      restaurantId: parsedRestaurantId,
      name: name.trim(),
      description: description?.trim() || null,
    });
  } catch (error) {
    if (error.code === "23505") {
      throw new Error("Tên danh mục đã tồn tại trong nhà hàng này");
    }

    throw error;
  }
};

// Cập nhật thông tin danh mục
const updateCategory = async (categoryId, data) => {
  const id = validateId(categoryId, "ID danh mục");

  const { name, description = null } = data;

  if (typeof name !== "string" || !name.trim()) {
    throw new Error("Tên danh mục không được để trống");
  }

  if (name.trim().length > 100) {
    throw new Error("Tên danh mục không được vượt quá 100 ký tự");
  }

  if (description !== null && typeof description !== "string") {
    throw new Error("Mô tả danh mục không hợp lệ");
  }

  const category = await foodCategoryRepository.getCategoryById(id);

  if (!category) {
    throw new Error("Không tìm thấy danh mục món ăn");
  }

  try {
    return await foodCategoryRepository.updateCategory(id, {
      name: name.trim(),
      description: description?.trim() || null,
    });
  } catch (error) {
    if (error.code === "23505") {
      throw new Error("Tên danh mục đã tồn tại trong nhà hàng này");
    }

    throw error;
  }
};

// Xóa danh mục
const deleteCategory = async (categoryId) => {
  const id = validateId(categoryId, "ID danh mục");

  const category = await foodCategoryRepository.getCategoryById(id);

  if (!category) {
    throw new Error("Không tìm thấy danh mục món ăn");
  }

  const deleted = await foodCategoryRepository.deleteCategory(id);

  if (!deleted) {
    throw new Error(
      "Không thể xóa danh mục vì vẫn còn món ăn thuộc danh mục này"
    );
  }

  return deleted;
};

// Bật/tắt danh mục
const updateCategoryStatus = async (categoryId, status) => {
  const id = validateId(categoryId, "ID danh mục");

  if (typeof status !== "boolean") {
    throw new Error("Trạng thái phải là true hoặc false");
  }

  const category = await foodCategoryRepository.getCategoryById(id);

  if (!category) {
    throw new Error("Không tìm thấy danh mục món ăn");
  }

  if (category.dang_hoat_dong === status) {
    throw new Error("Danh mục hiện đã ở trạng thái này");
  }

  return await foodCategoryRepository.updateCategoryStatus(id, status);
};

module.exports = {
  getCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
  updateCategoryStatus,
};
