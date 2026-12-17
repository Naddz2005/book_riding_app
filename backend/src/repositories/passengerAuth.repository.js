const { pool } = require("../config/db");

// Kiểm tra username, email và số điện thoại đã tồn tại
const findExistingAccount = async ({ ten_dang_nhap, email, so_dien_thoai }) => {
  const query = `
    SELECT ten_dang_nhap, email, so_dien_thoai
    FROM tai_khoan
    WHERE LOWER(ten_dang_nhap) = $1
       OR so_dien_thoai = $2
       OR (
         $3::varchar IS NOT NULL
         AND LOWER(email) = $3
       )
  `;

  const result = await pool.query(query, [
    ten_dang_nhap,
    so_dien_thoai,
    email || null,
  ]);

  return result.rows;
};

// Đăng ký Passenger bằng transaction
const registerPassenger = async ({
  ten_dang_nhap,
  email,
  so_dien_thoai,
  mat_khau_hash,
  ho_ten,
  ngay_sinh,
  gioi_tinh,
  anh_dai_dien,
}) => {
  const client = await pool.connect();

  try {
    await client.query("BEGIN");

    // Tạo tài khoản
    const accountQuery = `
      INSERT INTO tai_khoan (
        ten_dang_nhap,
        email,
        so_dien_thoai,
        mat_khau_hash,
        vai_tro,
        trang_thai
      )
      VALUES ($1, $2, $3, $4, 'PASSENGER', 'ACTIVE')
      RETURNING
        tai_khoan_id,
        ten_dang_nhap,
        email,
        so_dien_thoai,
        vai_tro,
        trang_thai,
        ngay_tao
    `;

    const accountResult = await client.query(accountQuery, [
      ten_dang_nhap,
      email || null,
      so_dien_thoai,
      mat_khau_hash,
    ]);

    const account = accountResult.rows[0];

    // Tạo hồ sơ khách hàng
    const customerQuery = `
      INSERT INTO khach_hang (
        tai_khoan_id,
        ho_ten,
        ngay_sinh,
        gioi_tinh,
        anh_dai_dien
      )
      VALUES ($1, $2, $3, $4, $5)
      RETURNING
        khach_hang_id,
        tai_khoan_id,
        ho_ten,
        ngay_sinh,
        gioi_tinh,
        anh_dai_dien,
        ngay_tao
    `;

    const customerResult = await client.query(customerQuery, [
      account.tai_khoan_id,
      ho_ten,
      ngay_sinh || null,
      gioi_tinh || null,
      anh_dai_dien || null,
    ]);

    const customer = customerResult.rows[0];

    await client.query("COMMIT");

    return { account, customer };
  } catch (error) {
    try {
      await client.query("ROLLBACK");
    } catch (rollbackError) {
      console.error(
        "Passenger registration rollback error:",
        rollbackError.message
      );
    }

    throw error;
  } finally {
    client.release();
  }
};

// Tìm tài khoản bằng username hoặc email
const findAccountByIdentifier = async (identifier) => {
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
    WHERE (
      LOWER(ten_dang_nhap) = $1
      OR LOWER(email) = $1
    )
    AND vai_tro = 'PASSENGER'
  `;

  const result = await pool.query(query, [identifier]);

  return result.rows[0] || null;
};

// Lấy thông tin Passenger theo tài khoản
const getPassengerByAccountId = async (accountId) => {
  const query = `
    SELECT
      tk.tai_khoan_id,
      tk.ten_dang_nhap,
      tk.email,
      tk.so_dien_thoai,
      tk.vai_tro,
      tk.trang_thai,
      tk.ngay_tao AS ngay_tao_tai_khoan,

      kh.khach_hang_id,
      kh.ho_ten,
      kh.ngay_sinh,
      kh.gioi_tinh,
      kh.anh_dai_dien,
      kh.ngay_tao AS ngay_tao_ho_so

    FROM tai_khoan tk

    INNER JOIN khach_hang kh
      ON tk.tai_khoan_id = kh.tai_khoan_id

    WHERE
      tk.tai_khoan_id = $1
      AND tk.vai_tro = 'PASSENGER'
  `;

  const result = await pool.query(query, [accountId]);

  return result.rows[0] || null;
};

// Cập nhật thông tin hồ sơ Passenger bằng transaction
const updatePassengerProfile = async (
  accountId,
  { email, so_dien_thoai, ho_ten, ngay_sinh, gioi_tinh, anh_dai_dien }
) => {
  const client = await pool.connect();

  try {
    await client.query("BEGIN");

    // Khóa tài khoản trong thời gian cập nhật
    const accountResult = await client.query(
      `
        SELECT tai_khoan_id, vai_tro, trang_thai
        FROM tai_khoan
        WHERE tai_khoan_id = $1
        FOR UPDATE
      `,
      [accountId]
    );

    const account = accountResult.rows[0];

    if (!account || account.vai_tro !== "PASSENGER") {
      const error = new Error("Không tìm thấy tài khoản khách hàng.");
      error.statusCode = 404;
      throw error;
    }

    if (account.trang_thai !== "ACTIVE") {
      const error = new Error("Tài khoản hiện không thể cập nhật hồ sơ.");
      error.statusCode = 403;
      throw error;
    }

    // Cập nhật thông tin tài khoản
    await client.query(
      `
        UPDATE tai_khoan
        SET
          email = $1,
          so_dien_thoai = $2
        WHERE tai_khoan_id = $3
      `,
      [email, so_dien_thoai, accountId]
    );

    // Cập nhật thông tin khách hàng
    const customerResult = await client.query(
      `
        UPDATE khach_hang
        SET
          ho_ten = $1,
          ngay_sinh = $2,
          gioi_tinh = $3,
          anh_dai_dien = $4
        WHERE tai_khoan_id = $5
        RETURNING khach_hang_id
      `,
      [ho_ten, ngay_sinh, gioi_tinh, anh_dai_dien, accountId]
    );

    if (customerResult.rowCount === 0) {
      const error = new Error("Không tìm thấy hồ sơ khách hàng.");
      error.statusCode = 404;
      throw error;
    }

    // Lấy hồ sơ mới nhất
    const profileResult = await client.query(
      `
        SELECT
          tk.tai_khoan_id,
          tk.ten_dang_nhap,
          tk.email,
          tk.so_dien_thoai,
          tk.vai_tro,
          tk.trang_thai,
          tk.ngay_tao AS ngay_tao_tai_khoan,
          kh.khach_hang_id,
          kh.ho_ten,
          kh.ngay_sinh,
          kh.gioi_tinh,
          kh.anh_dai_dien,
          kh.ngay_tao AS ngay_tao_ho_so
        FROM tai_khoan tk
        INNER JOIN khach_hang kh
          ON tk.tai_khoan_id = kh.tai_khoan_id
        WHERE tk.tai_khoan_id = $1
      `,
      [accountId]
    );

    await client.query("COMMIT");

    return profileResult.rows[0];
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
};

module.exports = {
  findExistingAccount,
  registerPassenger,
  findAccountByIdentifier,
  getPassengerByAccountId,
  updatePassengerProfile,
};
