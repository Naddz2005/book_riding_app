const { pool } = require("../config/db");

// Lấy danh sách tài khoản
const getAccounts = async ({
  page = 1,
  limit = 10,
  keyword = "",
  role = "",
  status = "",
}) => {
  const conditions = [];
  const values = [];

  // Tìm kiếm theo tên đăng nhập, email hoặc số điện thoại
  if (keyword) {
    values.push(`%${keyword}%`);

    conditions.push(`
      (
        ten_dang_nhap ILIKE $${values.length}
        OR email ILIKE $${values.length}
        OR so_dien_thoai ILIKE $${values.length}
      )
    `);
  }

  // Lọc theo vai trò
  if (role) {
    values.push(role);
    conditions.push(`vai_tro = $${values.length}`);
  }

  // Lọc theo trạng thái
  if (status) {
    values.push(status);
    conditions.push(`trang_thai = $${values.length}`);
  }

  const whereClause =
    conditions.length > 0 ? `WHERE ${conditions.join(" AND ")}` : "";

  // Đếm tổng số tài khoản phù hợp
  const countQuery = `
    SELECT COUNT(*) AS total
    FROM tai_khoan
    ${whereClause}
  `;

  const countResult = await pool.query(countQuery, values);
  const total = Number(countResult.rows[0].total);

  // Tính phân trang
  const offset = (page - 1) * limit;

  // Lấy dữ liệu tài khoản
  const dataQuery = `
    SELECT
      tai_khoan_id,
      ten_dang_nhap,
      email,
      so_dien_thoai,
      vai_tro,
      trang_thai,
      ngay_tao
    FROM tai_khoan
    ${whereClause}
    ORDER BY ngay_tao DESC
    LIMIT $${values.length + 1}
    OFFSET $${values.length + 2}
  `;

  const dataResult = await pool.query(dataQuery, [...values, limit, offset]);

  return {
    accounts: dataResult.rows,
    pagination: {
      page,
      limit,
      total,
      total_pages: Math.ceil(total / limit),
    },
  };
};

const getAccountById = async (accountId) => {
  const query = `
      SELECT
        tk.tai_khoan_id,
        tk.ten_dang_nhap,
        tk.email,
        tk.so_dien_thoai,
        tk.vai_tro,
        tk.trang_thai,
        tk.ngay_tao,
  
        kh.khach_hang_id,
        kh.ho_ten AS ten_khach_hang,
        kh.ngay_sinh,
        kh.gioi_tinh,
        kh.anh_dai_dien AS anh_dai_dien_khach_hang,
  
        tx.tai_xe_id,
        tx.ho_ten AS ten_tai_xe,
        tx.so_giay_phep_lai_xe,
        tx.trang_thai_ho_so,
        tx.dang_online,
        tx.dang_nhan_chuyen,
        tx.tong_chuyen_thanh_cong,
        tx.diem_danh_gia
  
      FROM tai_khoan tk
      LEFT JOIN khach_hang kh
        ON tk.tai_khoan_id = kh.tai_khoan_id
      LEFT JOIN tai_xe tx
        ON tk.tai_khoan_id = tx.tai_khoan_id
      WHERE tk.tai_khoan_id = $1
    `;

  const result = await pool.query(query, [accountId]);

  return result.rows[0] || null;
};

// Lấy tài khoản theo ID để kiểm tra trước khi thay đổi trạng thái
const findAccountById = async (accountId) => {
  const query = `
      SELECT
        tai_khoan_id,
        ten_dang_nhap,
        vai_tro,
        trang_thai
      FROM tai_khoan
      WHERE tai_khoan_id = $1
    `;

  const result = await pool.query(query, [accountId]);

  return result.rows[0] || null;
};

// Cập nhật trạng thái tài khoản
const updateAccountStatus = async (accountId, status) => {
  const query = `
      UPDATE tai_khoan
      SET trang_thai = $1
      WHERE tai_khoan_id = $2
      RETURNING
        tai_khoan_id,
        ten_dang_nhap,
        vai_tro,
        trang_thai
    `;

  const result = await pool.query(query, [status, accountId]);

  return result.rows[0] || null;
};

module.exports = {
  getAccounts,
  getAccountById,
  findAccountById,
  updateAccountStatus,
};
