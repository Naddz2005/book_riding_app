const { pool } = require("../config/db");

// Tìm tài khoản Admin theo tên đăng nhập hoặc email
const findAdminByIdentifier = async (identifier) => {
  const query = `
    SELECT
      tai_khoan_id,
      ten_dang_nhap,
      email,
      so_dien_thoai,
      mat_khau_hash,
      vai_tro,
      trang_thai
    FROM tai_khoan
    WHERE (ten_dang_nhap = $1 OR email = $1)
      AND vai_tro = 'ADMIN'
    LIMIT 1
  `;

  const result = await pool.query(query, [identifier]);

  return result.rows[0] || null;
};

module.exports = {
  findAdminByIdentifier,
};
