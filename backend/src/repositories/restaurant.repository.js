const { pool } = require("../config/db");

// Lấy danh sách nhà hàng, hỗ trợ tìm kiếm, lọc và phân trang
const getRestaurants = async ({ keyword, status, limit, offset }) => {
  const conditions = [];
  const values = [];

  if (keyword) {
    values.push(`%${keyword}%`);
    const index = values.length;

    conditions.push(`
            (
                ten_nha_hang ILIKE $${index}
                OR dia_chi ILIKE $${index}
                OR so_dien_thoai ILIKE $${index}
            )
        `);
  }

  if (status) {
    values.push(status);
    conditions.push(`trang_thai = $${values.length}`);
  }

  const whereClause = conditions.length
    ? `WHERE ${conditions.join(" AND ")}`
    : "";

  // Đếm tổng số nhà hàng
  const countQuery = `
        SELECT COUNT(*) AS total
        FROM nha_hang
        ${whereClause}
    `;

  const countResult = await pool.query(countQuery, values);

  // Lấy danh sách nhà hàng
  const dataQuery = `
        SELECT
            nha_hang_id,
            ten_nha_hang,
            mo_ta,
            dia_chi,
            so_dien_thoai,
            anh_dai_dien,
            diem_danh_gia,
            trang_thai,
            ngay_tao
        FROM nha_hang
        ${whereClause}
        ORDER BY ngay_tao DESC
        LIMIT $${values.length + 1}
        OFFSET $${values.length + 2}
    `;

  const dataResult = await pool.query(dataQuery, [...values, limit, offset]);

  return {
    total: Number(countResult.rows[0].total),
    restaurants: dataResult.rows,
  };
};

// Lấy thông tin chi tiết nhà hàng
const getRestaurantById = async (restaurantId) => {
  const query = `
        SELECT
            nha_hang_id,
            ten_nha_hang,
            mo_ta,
            dia_chi,
            ST_Y(vi_tri::geometry) AS latitude,
            ST_X(vi_tri::geometry) AS longitude,
            so_dien_thoai,
            anh_dai_dien,
            diem_danh_gia,
            trang_thai,
            ngay_tao
        FROM nha_hang
        WHERE nha_hang_id = $1
    `;

  const result = await pool.query(query, [restaurantId]);

  return result.rows[0] || null;
};

// Cập nhật trạng thái hoạt động nhà hàng
const updateRestaurantStatus = async (restaurantId, status) => {
  const query = `
        UPDATE nha_hang
        SET trang_thai = $1
        WHERE nha_hang_id = $2
        RETURNING
            nha_hang_id,
            ten_nha_hang,
            trang_thai
    `;

  const result = await pool.query(query, [status, restaurantId]);

  return result.rows[0] || null;
};

module.exports = {
  getRestaurants,
  getRestaurantById,
  updateRestaurantStatus,
};
