const { pool } = require("../config/db");

// Cập nhật thông tin cá nhân Admin
const updateAdminProfile = async (
  accountId,
  { ten_dang_nhap, email, so_dien_thoai }
) => {
  const query = `
    UPDATE tai_khoan
    SET
      ten_dang_nhap = $1,
      email = $2,
      so_dien_thoai = $3
    WHERE tai_khoan_id = $4
      AND vai_tro = 'ADMIN'
      AND trang_thai = 'ACTIVE'
    RETURNING
      tai_khoan_id,
      ten_dang_nhap,
      email,
      so_dien_thoai,
      vai_tro,
      trang_thai,
      ngay_tao
  `;

  const values = [ten_dang_nhap, email, so_dien_thoai, accountId];

  const result = await pool.query(query, values);

  return result.rows[0] || null;
};

// Lấy mật khẩu hiện tại của Admin
const getAdminPassword = async (accountId) => {
  const query = `
      SELECT mat_khau_hash
      FROM tai_khoan
      WHERE tai_khoan_id = $1
        AND vai_tro = 'ADMIN'
        AND trang_thai = 'ACTIVE'
    `;

  const result = await pool.query(query, [accountId]);

  return result.rows[0] || null;
};

// Cập nhật mật khẩu mới của Admin
const updateAdminPassword = async (accountId, newPasswordHash) => {
  const query = `
      UPDATE tai_khoan
      SET mat_khau_hash = $1
      WHERE tai_khoan_id = $2
        AND vai_tro = 'ADMIN'
        AND trang_thai = 'ACTIVE'
      RETURNING
        tai_khoan_id,
        ten_dang_nhap,
        email,
        so_dien_thoai,
        vai_tro
    `;

  const result = await pool.query(query, [newPasswordHash, accountId]);

  return result.rows[0] || null;
};

module.exports = {
  updateAdminProfile,
  getAdminPassword,
  updateAdminPassword,
};
