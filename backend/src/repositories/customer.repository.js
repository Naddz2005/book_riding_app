const { pool } = require("../config/db");

/**
 * Lấy danh sách khách hàng
 */
const getCustomers = async ({ keyword, status, limit, offset }) => {
  const conditions = [];
  const values = [];

  // Tìm kiếm theo tên, username, email, số điện thoại
  if (keyword) {
    values.push(`%${keyword}%`);

    conditions.push(`
      (
        kh.ho_ten ILIKE $${values.length}
        OR tk.ten_dang_nhap ILIKE $${values.length}
        OR tk.email ILIKE $${values.length}
        OR tk.so_dien_thoai ILIKE $${values.length}
      )
    `);
  }

  // Lọc theo trạng thái tài khoản
  if (status) {
    values.push(status);
    conditions.push(`tk.trang_thai = $${values.length}`);
  }

  const whereClause = conditions.length
    ? `WHERE ${conditions.join(" AND ")}`
    : "";

  // Đếm tổng số khách hàng
  const countQuery = `
    SELECT COUNT(*) AS total
    FROM khach_hang kh
    INNER JOIN tai_khoan tk
      ON kh.tai_khoan_id = tk.tai_khoan_id
    ${whereClause}
  `;

  const dataValues = [...values];

  dataValues.push(limit);
  const limitIndex = dataValues.length;

  dataValues.push(offset);
  const offsetIndex = dataValues.length;

  // Lấy danh sách khách hàng
  const dataQuery = `
    SELECT
      kh.khach_hang_id,
      kh.tai_khoan_id,
      kh.ho_ten,
      kh.ngay_sinh,
      kh.gioi_tinh,
      kh.anh_dai_dien,
      kh.ngay_tao AS ngay_tao_ho_so,

      tk.ten_dang_nhap,
      tk.email,
      tk.so_dien_thoai,
      tk.trang_thai,
      tk.ngay_tao AS ngay_tao_tai_khoan

    FROM khach_hang kh
    INNER JOIN tai_khoan tk
      ON kh.tai_khoan_id = tk.tai_khoan_id

    ${whereClause}

    ORDER BY kh.ngay_tao DESC
    LIMIT $${limitIndex}
    OFFSET $${offsetIndex}
  `;

  const [countResult, dataResult] = await Promise.all([
    pool.query(countQuery, values),
    pool.query(dataQuery, dataValues),
  ]);

  return {
    total: Number(countResult.rows[0].total),
    customers: dataResult.rows,
  };
};

/**
 * Lấy thông tin chi tiết khách hàng
 */
const getCustomerById = async (customerId) => {
  const query = `
      SELECT
        kh.khach_hang_id,
        kh.tai_khoan_id,
        kh.ho_ten,
        kh.ngay_sinh,
        kh.gioi_tinh,
        kh.anh_dai_dien,
        kh.ngay_tao AS ngay_tao_ho_so,
  
        tk.ten_dang_nhap,
        tk.email,
        tk.so_dien_thoai,
        tk.trang_thai,
        tk.ngay_tao AS ngay_tao_tai_khoan
  
      FROM khach_hang kh
      INNER JOIN tai_khoan tk
        ON kh.tai_khoan_id = tk.tai_khoan_id
  
      WHERE kh.khach_hang_id = $1
    `;

  const result = await pool.query(query, [customerId]);

  return result.rows[0] || null;
};

/**
 * Khóa tài khoản khách hàng
 */
const lockCustomer = async (customerId) => {
  const query = `
      UPDATE tai_khoan tk
      SET trang_thai = 'LOCKED'
      WHERE tk.tai_khoan_id = (
        SELECT kh.tai_khoan_id
        FROM khach_hang kh
        WHERE kh.khach_hang_id = $1
      )
      AND tk.vai_tro = 'PASSENGER'
      AND tk.trang_thai = 'ACTIVE'
      RETURNING
        tk.tai_khoan_id,
        tk.ten_dang_nhap,
        tk.so_dien_thoai,
        tk.email,
        tk.trang_thai
    `;

  const result = await pool.query(query, [customerId]);

  return result.rows[0] || null;
};

/**
 * Mở khóa tài khoản khách hàng
 */
const unlockCustomer = async (customerId) => {
  const query = `
      UPDATE tai_khoan tk
      SET trang_thai = 'ACTIVE'
      WHERE tk.tai_khoan_id = (
        SELECT kh.tai_khoan_id
        FROM khach_hang kh
        WHERE kh.khach_hang_id = $1
      )
      AND tk.vai_tro = 'PASSENGER'
      AND tk.trang_thai = 'LOCKED'
      RETURNING
        tk.tai_khoan_id,
        tk.ten_dang_nhap,
        tk.so_dien_thoai,
        tk.email,
        tk.trang_thai
    `;

  const result = await pool.query(query, [customerId]);

  return result.rows[0] || null;
};

module.exports = {
  getCustomers,
  getCustomerById,
  lockCustomer,
  unlockCustomer,
};
