const menuItemRepository = require("../repositories/menuItem.repository");

const validateId = (id, fieldName = "ID") => {
  const parsedId = Number(id);

  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error(`${fieldName} không hợp lệ`);
  }

  return parsedId;
};

// Lấy danh sách món ăn
const getMenuItems = async (query) => {
  const {
    restaurantId,
    categoryId,
    keyword,
    status,
    page = 1,
    limit = 10,
  } = query;

  let parsedRestaurantId;
  let parsedCategoryId;

  if (restaurantId !== undefined && restaurantId !== "") {
    parsedRestaurantId = validateId(restaurantId, "ID nhà hàng");
  }

  if (categoryId !== undefined && categoryId !== "") {
    parsedCategoryId = validateId(categoryId, "ID danh mục");
  }

  if (status !== undefined && !["true", "false"].includes(status)) {
    throw new Error("Trạng thái món ăn không hợp lệ (true/false)");
  }

  const parsedPage = Number(page);
  const parsedLimit = Number(limit);

  if (!Number.isInteger(parsedPage) || parsedPage < 1) {
    throw new Error("Số trang phải là số nguyên lớn hơn 0");
  }

  if (!Number.isInteger(parsedLimit) || parsedLimit < 1 || parsedLimit > 100) {
    throw new Error("Limit phải nằm trong khoảng từ 1 đến 100");
  }

  return menuItemRepository.getMenuItems({
    restaurantId: parsedRestaurantId,
    categoryId: parsedCategoryId,
    keyword: keyword?.trim() || "",
    status: status === undefined ? undefined : status === "true",
    limit: parsedLimit,
    offset: (parsedPage - 1) * parsedLimit,
  });
};

// Lấy chi tiết món ăn
const getMenuItemById = async (menuItemId) => {
  const id = validateId(menuItemId, "ID món ăn");

  const menuItem = await menuItemRepository.getMenuItemById(id);

  if (!menuItem) {
    throw new Error("Không tìm thấy món ăn");
  }

  return menuItem;
};

// Kiểm tra danh mục trước khi thêm/cập nhật món ăn
const validateCategory = async (categoryId) => {
  const parsedCategoryId = validateId(categoryId, "ID danh mục");

  const category = await menuItemRepository.findCategoryById(parsedCategoryId);

  if (!category) {
    throw new Error("Không tìm thấy danh mục món ăn");
  }

  if (!category.dang_hoat_dong) {
    throw new Error("Không thể thêm món ăn vào danh mục đã ngừng hoạt động");
  }

  if (category.trang_thai_nha_hang !== "OPEN") {
    throw new Error("Không thể quản lý món ăn của nhà hàng đang đóng cửa");
  }

  return parsedCategoryId;
};

// Kiểm tra dữ liệu món ăn
const validateMenuItemData = ({ name, description, price, image }) => {
  if (typeof name !== "string" || !name.trim()) {
    throw new Error("Tên món ăn không được để trống");
  }

  if (name.trim().length > 150) {
    throw new Error("Tên món ăn không được vượt quá 150 ký tự");
  }

  if (
    description !== undefined &&
    description !== null &&
    typeof description !== "string"
  ) {
    throw new Error("Mô tả món ăn không hợp lệ");
  }

  const parsedPrice = Number(price);

  if (!Number.isFinite(parsedPrice) || parsedPrice < 0) {
    throw new Error("Giá món ăn phải là số lớn hơn hoặc bằng 0");
  }

  if (image !== undefined && image !== null && typeof image !== "string") {
    throw new Error("Đường dẫn hình ảnh không hợp lệ");
  }

  return {
    name: name.trim(),
    description: description?.trim() || null,
    price: parsedPrice,
    image: image?.trim() || null,
  };
};

// Thêm món ăn
const createMenuItem = async (data) => {
  const { categoryId, name, description, price, image } = data;

  const parsedCategoryId = await validateCategory(categoryId);

  const validatedData = validateMenuItemData({
    name,
    description,
    price,
    image,
  });

  return menuItemRepository.createMenuItem({
    categoryId: parsedCategoryId,
    ...validatedData,
  });
};

// Cập nhật món ăn
const updateMenuItem = async (menuItemId, data) => {
  const id = validateId(menuItemId, "ID món ăn");

  const existingMenuItem = await menuItemRepository.getMenuItemById(id);

  if (!existingMenuItem) {
    throw new Error("Không tìm thấy món ăn");
  }

  const { categoryId, name, description, price, image } = data;

  const parsedCategoryId = await validateCategory(categoryId);

  const validatedData = validateMenuItemData({
    name,
    description,
    price,
    image,
  });

  return menuItemRepository.updateMenuItem(id, {
    categoryId: parsedCategoryId,
    ...validatedData,
  });
};

// Xóa món ăn
const deleteMenuItem = async (menuItemId) => {
  const id = validateId(menuItemId, "ID món ăn");

  const existingMenuItem = await menuItemRepository.getMenuItemById(id);

  if (!existingMenuItem) {
    throw new Error("Không tìm thấy món ăn");
  }

  const deleted = await menuItemRepository.deleteMenuItem(id);

  if (!deleted) {
    throw new Error(
      "Không thể xóa món ăn vì món ăn đã được sử dụng trong đơn hàng. Hãy ngừng kinh doanh món ăn này."
    );
  }

  return deleted;
};

// Bật/tắt trạng thái kinh doanh
const updateMenuItemStatus = async (menuItemId, status) => {
  const id = validateId(menuItemId, "ID món ăn");

  if (typeof status !== "boolean") {
    throw new Error("Trạng thái phải là true hoặc false");
  }

  const existingMenuItem = await menuItemRepository.getMenuItemById(id);

  if (!existingMenuItem) {
    throw new Error("Không tìm thấy món ăn");
  }

  if (existingMenuItem.dang_kinh_doanh === status) {
    throw new Error("Món ăn hiện đã ở trạng thái này");
  }

  return menuItemRepository.updateMenuItemStatus(id, status);
};

module.exports = {
  getMenuItems,
  getMenuItemById,
  createMenuItem,
  updateMenuItem,
  deleteMenuItem,
  updateMenuItemStatus,
};
