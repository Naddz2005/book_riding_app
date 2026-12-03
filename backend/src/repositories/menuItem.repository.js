const { pool } = require("../config/db");

// Lấy danh sách món ăn
const getMenuItems = async ({
  restaurantId,
  categoryId,
  keyword,
  status,
  limit,
  offset,
}) => {
  const conditions = [];
  const values = [];

  if (restaurantId) {
    values.push(restaurantId);
    conditions.push(`nh.nha_hang_id = $${values.length}`);
  }

  if (categoryId) {
    values.push(categoryId);
    conditions.push(`dm.danh_muc_mon_an_id = $${values.length}`);
  }

  if (keyword) {
    values.push(`%${keyword}%`);
    conditions.push(`(
            ma.ten_mon_an ILIKE $${values.length}
            OR ma.mo_ta ILIKE $${values.length}
        )`);
  }

  if (status !== undefined) {
    values.push(status);
    conditions.push(`ma.dang_kinh_doanh = $${values.length}`);
  }

  const whereClause = conditions.length
    ? `WHERE ${conditions.join(" AND ")}`
    : "";

  // Đếm tổng số món ăn
  const countQuery = `
        SELECT COUNT(*) AS total
        FROM mon_an ma
        JOIN danh_muc_mon_an dm
            ON ma.danh_muc_mon_an_id = dm.danh_muc_mon_an_id
        JOIN nha_hang nh
            ON dm.nha_hang_id = nh.nha_hang_id
        ${whereClause}
    `;

  const countResult = await pool.query(countQuery, values);
  const total = Number(countResult.rows[0].total);

  // Lấy danh sách món ăn
  const dataQuery = `
        SELECT
            ma.mon_an_id,
            ma.danh_muc_mon_an_id,
            ma.ten_mon_an,
            ma.mo_ta,
            ma.gia,
            ma.hinh_anh,
            ma.dang_kinh_doanh,
            ma.ngay_tao,

            dm.ten_danh_muc,
            dm.dang_hoat_dong,

            nh.nha_hang_id,
            nh.ten_nha_hang,
            nh.trang_thai AS trang_thai_nha_hang

        FROM mon_an ma
        JOIN danh_muc_mon_an dm
            ON ma.danh_muc_mon_an_id = dm.danh_muc_mon_an_id
        JOIN nha_hang nh
            ON dm.nha_hang_id = nh.nha_hang_id

        ${whereClause}

        ORDER BY ma.mon_an_id DESC
        LIMIT $${values.length + 1}
        OFFSET $${values.length + 2}
    `;

  const dataResult = await pool.query(dataQuery, [...values, limit, offset]);

  return {
    total,
    menuItems: dataResult.rows,
  };
};

// Lấy chi tiết món ăn
const getMenuItemById = async (menuItemId) => {
  const query = `
        SELECT
            ma.mon_an_id,
            ma.danh_muc_mon_an_id,
            ma.ten_mon_an,
            ma.mo_ta,
            ma.gia,
            ma.hinh_anh,
            ma.dang_kinh_doanh,
            ma.ngay_tao,

            dm.ten_danh_muc,
            dm.dang_hoat_dong,

            nh.nha_hang_id,
            nh.ten_nha_hang,
            nh.trang_thai AS trang_thai_nha_hang

        FROM mon_an ma
        JOIN danh_muc_mon_an dm
            ON ma.danh_muc_mon_an_id = dm.danh_muc_mon_an_id
        JOIN nha_hang nh
            ON dm.nha_hang_id = nh.nha_hang_id

        WHERE ma.mon_an_id = $1
    `;

  const result = await pool.query(query, [menuItemId]);

  return result.rows[0] || null;
};

// Kiểm tra danh mục có tồn tại không
const findCategoryById = async (categoryId) => {
  const query = `
        SELECT
            dm.danh_muc_mon_an_id,
            dm.nha_hang_id,
            dm.dang_hoat_dong,
            nh.trang_thai AS trang_thai_nha_hang
        FROM danh_muc_mon_an dm
        JOIN nha_hang nh
            ON dm.nha_hang_id = nh.nha_hang_id
        WHERE dm.danh_muc_mon_an_id = $1
    `;

  const result = await pool.query(query, [categoryId]);

  return result.rows[0] || null;
};

// Thêm món ăn
const createMenuItem = async ({
  categoryId,
  name,
  description,
  price,
  image,
}) => {
  const query = `
        INSERT INTO mon_an (
            danh_muc_mon_an_id,
            ten_mon_an,
            mo_ta,
            gia,
            hinh_anh
        )
        VALUES ($1, $2, $3, $4, $5)
        RETURNING *
    `;

  const values = [categoryId, name, description, price, image];

  const result = await pool.query(query, values);

  return result.rows[0];
};

// Cập nhật thông tin món ăn
const updateMenuItem = async (
  menuItemId,
  { categoryId, name, description, price, image }
) => {
  const query = `
        UPDATE mon_an
        SET
            danh_muc_mon_an_id = $1,
            ten_mon_an = $2,
            mo_ta = $3,
            gia = $4,
            hinh_anh = $5
        WHERE mon_an_id = $6
        RETURNING *
    `;

  const values = [categoryId, name, description, price, image, menuItemId];

  const result = await pool.query(query, values);

  return result.rows[0] || null;
};

// Xóa món ăn
const deleteMenuItem = async (menuItemId) => {
  const query = `
        DELETE FROM mon_an
        WHERE mon_an_id = $1
        AND NOT EXISTS (
            SELECT 1
            FROM chi_tiet_don_food ct
            WHERE ct.mon_an_id = mon_an.mon_an_id
        )
        RETURNING *
    `;

  const result = await pool.query(query, [menuItemId]);

  return result.rows[0] || null;
};

// Cập nhật trạng thái kinh doanh
const updateMenuItemStatus = async (menuItemId, status) => {
  const query = `
        UPDATE mon_an
        SET dang_kinh_doanh = $1
        WHERE mon_an_id = $2
        RETURNING *
    `;

  const result = await pool.query(query, [status, menuItemId]);

  return result.rows[0] || null;
};

module.exports = {
  getMenuItems,
  getMenuItemById,
  findCategoryById,
  createMenuItem,
  updateMenuItem,
  deleteMenuItem,
  updateMenuItemStatus,
};
