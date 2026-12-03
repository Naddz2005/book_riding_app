const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");

const {
  findAdminByIdentifier,
} = require("../repositories/adminAuth.repository");

// Xử lý đăng nhập Admin
const loginAdmin = async ({ identifier, password }) => {
  // 1. Tìm tài khoản
  const admin = await findAdminByIdentifier(identifier);

  if (!admin) {
    throw new Error("Tên đăng nhập hoặc mật khẩu không chính xác.");
  }

  // 2. Kiểm tra trạng thái tài khoản
  if (admin.trang_thai !== "ACTIVE") {
    throw new Error("Tài khoản Admin hiện không hoạt động.");
  }

  // 3. Kiểm tra mật khẩu BCrypt
  const isPasswordValid = await bcrypt.compare(password, admin.mat_khau_hash);

  if (!isPasswordValid) {
    throw new Error("Tên đăng nhập hoặc mật khẩu không chính xác.");
  }

  // 4. Kiểm tra JWT_SECRET
  if (!process.env.JWT_SECRET) {
    throw new Error("JWT_SECRET chưa được cấu hình.");
  }

  // 5. Tạo JWT
  const token = jwt.sign(
    {
      role: admin.vai_tro,
    },
    process.env.JWT_SECRET,
    {
      subject: String(admin.tai_khoan_id),
      expiresIn: "1d",
    }
  );

  // 6. Trả kết quả
  return {
    token,
    admin: {
      tai_khoan_id: admin.tai_khoan_id,
      ten_dang_nhap: admin.ten_dang_nhap,
      email: admin.email,
      so_dien_thoai: admin.so_dien_thoai,
      vai_tro: admin.vai_tro,
    },
  };
};

module.exports = {
  loginAdmin,
};
