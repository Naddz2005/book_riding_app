const { pool } = require("../config/db");

// Lấy danh sách dịch vụ
const getServices = async ({ keyword, status, limit, offset }) => {
  const conditions = [];
  const values = [];

  if (keyword) {
    values.push(`%${keyword}%`);
    conditions.push(
      `(ma_dich_vu ILIKE $${values.length}
        OR ten_dich_vu ILIKE $${values.length})`
    );
  }

  if (status !== undefined && status !== null && status !== "") {
    values.push(status);
    conditions.push(`trang_thai = $${values.length}`);
  }

  const whereClause = conditions.length
    ? `WHERE ${conditions.join(" AND ")}`
    : "";

  const countQuery = `
    SELECT COUNT(*) AS total
    FROM loai_dich_vu
    ${whereClause}
  `;

  const countResult = await pool.query(countQuery, values);

  const dataValues = [...values, limit, offset];

  const dataQuery = `
    SELECT
      loai_dich_vu_id,
      ma_dich_vu,
      ten_dich_vu,
      mo_ta,
      gia_co_ban,
      gia_moi_km,
      trang_thai,
      ngay_tao
    FROM loai_dich_vu
    ${whereClause}
    ORDER BY loai_dich_vu_id ASC
    LIMIT $${values.length + 1}
    OFFSET $${values.length + 2}
  `;

  const dataResult = await pool.query(dataQuery, dataValues);

  return {
    total: Number(countResult.rows[0].total),
    services: dataResult.rows,
  };
};

// Lấy thông tin chi tiết dịch vụ
const getServiceById = async (serviceId) => {
  const query = `
    SELECT
      loai_dich_vu_id,
      ma_dich_vu,
      ten_dich_vu,
      mo_ta,
      gia_co_ban,
      gia_moi_km,
      trang_thai,
      ngay_tao
    FROM loai_dich_vu
    WHERE loai_dich_vu_id = $1
  `;

  const result = await pool.query(query, [serviceId]);

  return result.rows[0] || null;
};

// Kiểm tra mã dịch vụ đã tồn tại
const findServiceByCode = async (serviceCode) => {
  const query = `
    SELECT loai_dich_vu_id
    FROM loai_dich_vu
    WHERE ma_dich_vu = $1
  `;

  const result = await pool.query(query, [serviceCode]);

  return result.rows[0] || null;
};

// Thêm dịch vụ mới
const createService = async ({
  ma_dich_vu,
  ten_dich_vu,
  mo_ta,
  gia_co_ban,
  gia_moi_km,
}) => {
  const query = `
    INSERT INTO loai_dich_vu (
      ma_dich_vu,
      ten_dich_vu,
      mo_ta,
      gia_co_ban,
      gia_moi_km
    )
    VALUES ($1, $2, $3, $4, $5)
    RETURNING
      loai_dich_vu_id,
      ma_dich_vu,
      ten_dich_vu,
      mo_ta,
      gia_co_ban,
      gia_moi_km,
      trang_thai,
      ngay_tao
  `;

  const values = [ma_dich_vu, ten_dich_vu, mo_ta, gia_co_ban, gia_moi_km];

  const result = await pool.query(query, values);

  return result.rows[0];
};

// Cập nhật thông tin dịch vụ
const updateService = async (
  serviceId,
  { ten_dich_vu, mo_ta, gia_co_ban, gia_moi_km }
) => {
  const query = `
    UPDATE loai_dich_vu
    SET
      ten_dich_vu = $1,
      mo_ta = $2,
      gia_co_ban = $3,
      gia_moi_km = $4
    WHERE loai_dich_vu_id = $5
    RETURNING
      loai_dich_vu_id,
      ma_dich_vu,
      ten_dich_vu,
      mo_ta,
      gia_co_ban,
      gia_moi_km,
      trang_thai,
      ngay_tao
  `;

  const values = [ten_dich_vu, mo_ta, gia_co_ban, gia_moi_km, serviceId];

  const result = await pool.query(query, values);

  return result.rows[0] || null;
};

// Bật / tắt dịch vụ
const updateServiceStatus = async (serviceId, status) => {
  const query = `
    UPDATE loai_dich_vu
    SET trang_thai = $1
    WHERE loai_dich_vu_id = $2
    RETURNING
      loai_dich_vu_id,
      ma_dich_vu,
      ten_dich_vu,
      trang_thai
  `;

  const result = await pool.query(query, [status, serviceId]);

  return result.rows[0] || null;
};

module.exports = {
  getServices,
  getServiceById,
  findServiceByCode,
  createService,
  updateService,
  updateServiceStatus,
};
