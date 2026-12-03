const { pool } = require("../config/db");

// Lấy danh sách tài xế
const getDrivers = async ({ keyword, status, limit, offset }) => {
  const conditions = [];
  const values = [];

  if (keyword) {
    values.push(`%${keyword}%`);

    conditions.push(`
      (
        tx.ho_ten ILIKE $${values.length}
        OR tk.so_dien_thoai ILIKE $${values.length}
        OR tx.so_giay_phep_lai_xe ILIKE $${values.length}
      )
    `);
  }

  if (status) {
    values.push(status);
    conditions.push(`tx.trang_thai_ho_so = $${values.length}`);
  }

  const whereClause = conditions.length
    ? `WHERE ${conditions.join(" AND ")}`
    : "";

  const countQuery = `
    SELECT COUNT(*) AS total
    FROM tai_xe tx
    INNER JOIN tai_khoan tk
      ON tx.tai_khoan_id = tk.tai_khoan_id
    ${whereClause}
  `;

  const dataValues = [...values];

  dataValues.push(limit);
  const limitIndex = dataValues.length;

  dataValues.push(offset);
  const offsetIndex = dataValues.length;

  const dataQuery = `
    SELECT
      tx.tai_xe_id,
      tx.tai_khoan_id,
      tx.ho_ten,
      tx.so_giay_phep_lai_xe,
      tx.trang_thai_ho_so,
      tx.dang_online,
      tx.dang_nhan_chuyen,
      tx.tong_chuyen_thanh_cong,
      tx.diem_danh_gia,
      tx.ngay_tao,
      tk.ten_dang_nhap,
      tk.so_dien_thoai,
      tk.email,
      tk.trang_thai AS trang_thai_tai_khoan
    FROM tai_xe tx
    INNER JOIN tai_khoan tk
      ON tx.tai_khoan_id = tk.tai_khoan_id
    ${whereClause}
    ORDER BY tx.ngay_tao DESC
    LIMIT $${limitIndex}
    OFFSET $${offsetIndex}
  `;

  const [countResult, dataResult] = await Promise.all([
    pool.query(countQuery, values),
    pool.query(dataQuery, dataValues),
  ]);

  return {
    total: Number(countResult.rows[0].total),
    drivers: dataResult.rows,
  };
};

// Lấy thông tin chi tiết tài xế
const getDriverById = async (driverId) => {
  const query = `
      SELECT
        tx.tai_xe_id,
        tx.tai_khoan_id,
        tx.ho_ten,
        tx.so_giay_phep_lai_xe,
        tx.trang_thai_ho_so,
        tx.dang_online,
        tx.dang_nhan_chuyen,
        tx.tong_chuyen_thanh_cong,
        tx.diem_danh_gia,
        tx.ngay_tao,
  
        tk.ten_dang_nhap,
        tk.email,
        tk.so_dien_thoai,
        tk.trang_thai AS trang_thai_tai_khoan,
        tk.ngay_tao AS ngay_tao_tai_khoan
  
      FROM tai_xe tx
      INNER JOIN tai_khoan tk
        ON tx.tai_khoan_id = tk.tai_khoan_id
      WHERE tx.tai_xe_id = $1
    `;

  const result = await pool.query(query, [driverId]);

  return result.rows[0] || null;
};

// Cập nhật trạng thái hồ sơ tài xế
const updateDriverApplicationStatus = async (driverId, status) => {
  const query = `
      UPDATE tai_xe
      SET trang_thai_ho_so = $1
      WHERE tai_xe_id = $2
        AND trang_thai_ho_so = 'PENDING'
      RETURNING
        tai_xe_id,
        tai_khoan_id,
        ho_ten,
        trang_thai_ho_so
    `;

  const result = await pool.query(query, [status, driverId]);

  return result.rows[0] || null;
};

/**
 * Tạm khóa tài xế
 */
const suspendDriver = async (driverId) => {
  const query = `
      UPDATE tai_xe
      SET
        trang_thai_ho_so = 'SUSPENDED',
        dang_online = FALSE,
        dang_nhan_chuyen = FALSE
      WHERE tai_xe_id = $1
        AND trang_thai_ho_so = 'APPROVED'
      RETURNING
        tai_xe_id,
        tai_khoan_id,
        ho_ten,
        trang_thai_ho_so,
        dang_online,
        dang_nhan_chuyen
    `;

  const result = await pool.query(query, [driverId]);

  return result.rows[0] || null;
};

/**
 * Mở khóa tài xế
 */
const unsuspendDriver = async (driverId) => {
  const query = `
      UPDATE tai_xe
      SET
        trang_thai_ho_so = 'APPROVED',
        dang_online = FALSE,
        dang_nhan_chuyen = FALSE
      WHERE tai_xe_id = $1
        AND trang_thai_ho_so = 'SUSPENDED'
      RETURNING
        tai_xe_id,
        tai_khoan_id,
        ho_ten,
        trang_thai_ho_so,
        dang_online,
        dang_nhan_chuyen
    `;

  const result = await pool.query(query, [driverId]);

  return result.rows[0] || null;
};

module.exports = {
  getDrivers,
  getDriverById,
  updateDriverApplicationStatus,
  suspendDriver,
  unsuspendDriver,
};
