const { pool } = require("../config/db");

// Lấy danh sách danh mục, hỗ trợ tìm kiếm, lọc và phân trang
const getCategories = async ({
  restaurantId,
  keyword,
  status,
  limit,
  offset,
}) => {
  const conditions = [];
  const values = [];

  if (restaurantId) {
    values.push(restaurantId);
    conditions.push(`dm.nha_hang_id = $${values.length}`);
  }

  if (keyword) {
    values.push(`%${keyword}%`);
    conditions.push(`dm.ten_danh_muc ILIKE $${values.length}`);
  }

  if (status !== undefined && status !== null) {
    values.push(status);
    conditions.push(`dm.dang_hoat_dong = $${values.length}`);
  }

  const whereClause = conditions.length
    ? `WHERE ${conditions.join(" AND ")}`
    : "";

  // Đếm tổng số danh mục
  const countQuery = `
        SELECT COUNT(*) AS total
        FROM danh_muc_mon_an dm
        ${whereClause}
    `;

  const countResult = await pool.query(countQuery, values);

  // Lấy danh sách danh mục
  const dataQuery = `
        SELECT
            dm.danh_muc_mon_an_id,
            dm.nha_hang_id,
            nh.ten_nha_hang,
            dm.ten_danh_muc,
            dm.mo_ta,
            dm.dang_hoat_dong,
            (
                SELECT COUNT(*)
                FROM mon_an ma
                WHERE ma.danh_muc_mon_an_id = dm.danh_muc_mon_an_id
            ) AS so_luong_mon_an
        FROM danh_muc_mon_an dm
        JOIN nha_hang nh
            ON nh.nha_hang_id = dm.nha_hang_id
        ${whereClause}
        ORDER BY dm.danh_muc_mon_an_id DESC
        LIMIT $${values.length + 1}
        OFFSET $${values.length + 2}
    `;

  const dataResult = await pool.query(dataQuery, [...values, limit, offset]);

  return {
    total: Number(countResult.rows[0].total),
    categories: dataResult.rows,
  };
};

// Lấy chi tiết danh mục
const getCategoryById = async (categoryId) => {
  const query = `
        SELECT
            dm.danh_muc_mon_an_id,
            dm.nha_hang_id,
            nh.ten_nha_hang,
            dm.ten_danh_muc,
            dm.mo_ta,
            dm.dang_hoat_dong,
            (
                SELECT COUNT(*)
                FROM mon_an ma
                WHERE ma.danh_muc_mon_an_id = dm.danh_muc_mon_an_id
            ) AS so_luong_mon_an
        FROM danh_muc_mon_an dm
        JOIN nha_hang nh
            ON nh.nha_hang_id = dm.nha_hang_id
        WHERE dm.danh_muc_mon_an_id = $1
    `;

  const result = await pool.query(query, [categoryId]);

  return result.rows[0] || null;
};

// Thêm danh mục món ăn
const createCategory = async ({ restaurantId, name, description }) => {
  const query = `
        INSERT INTO danh_muc_mon_an (
            nha_hang_id,
            ten_danh_muc,
            mo_ta
        )
        VALUES ($1, $2, $3)
        RETURNING
            danh_muc_mon_an_id,
            nha_hang_id,
            ten_danh_muc,
            mo_ta,
            dang_hoat_dong
    `;

  const result = await pool.query(query, [restaurantId, name, description]);

  return result.rows[0];
};

// Cập nhật thông tin danh mục
const updateCategory = async (categoryId, { name, description }) => {
  const query = `
        UPDATE danh_muc_mon_an
        SET
            ten_danh_muc = $1,
            mo_ta = $2
        WHERE danh_muc_mon_an_id = $3
        RETURNING
            danh_muc_mon_an_id,
            nha_hang_id,
            ten_danh_muc,
            mo_ta,
            dang_hoat_dong
    `;

  const result = await pool.query(query, [name, description, categoryId]);

  return result.rows[0] || null;
};

// Xóa danh mục khi không còn món ăn
const deleteCategory = async (categoryId) => {
  const query = `
        DELETE FROM danh_muc_mon_an dm
        WHERE dm.danh_muc_mon_an_id = $1
          AND NOT EXISTS (
              SELECT 1
              FROM mon_an ma
              WHERE ma.danh_muc_mon_an_id = dm.danh_muc_mon_an_id
          )
        RETURNING
            danh_muc_mon_an_id,
            nha_hang_id,
            ten_danh_muc
    `;

  const result = await pool.query(query, [categoryId]);

  return result.rows[0] || null;
};

// Bật/tắt hoạt động danh mục
const updateCategoryStatus = async (categoryId, status) => {
  const query = `
        UPDATE danh_muc_mon_an
        SET dang_hoat_dong = $1
        WHERE danh_muc_mon_an_id = $2
        RETURNING
            danh_muc_mon_an_id,
            nha_hang_id,
            ten_danh_muc,
            dang_hoat_dong
    `;

  const result = await pool.query(query, [status, categoryId]);

  return result.rows[0] || null;
};

module.exports = {
  getCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
  updateCategoryStatus,
};
