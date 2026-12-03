const bcrypt = require("bcrypt");

const adminProfileRepository = require("../repositories/adminProfile.repository");

const updateAdminProfile = async (accountId, profileData) => {
  const parsedId = Number(accountId);

  // Kiểm tra ID tài khoản
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID tài khoản không hợp lệ.");
  }

  const { ten_dang_nhap, email, so_dien_thoai } = profileData;

  // Kiểm tra dữ liệu đầu vào
  if (!ten_dang_nhap || !so_dien_thoai) {
    throw new Error("Tên đăng nhập và số điện thoại không được để trống.");
  }

  if (typeof ten_dang_nhap !== "string" || ten_dang_nhap.trim().length < 3) {
    throw new Error("Tên đăng nhập phải có ít nhất 3 ký tự.");
  }

  if (
    typeof so_dien_thoai !== "string" ||
    !/^[0-9]{10,11}$/.test(so_dien_thoai.trim())
  ) {
    throw new Error("Số điện thoại phải gồm 10 hoặc 11 chữ số.");
  }

  if (
    email !== null &&
    email !== undefined &&
    email !== "" &&
    (typeof email !== "string" ||
      !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim()))
  ) {
    throw new Error("Email không hợp lệ.");
  }

  const result = await adminProfileRepository.updateAdminProfile(parsedId, {
    ten_dang_nhap: ten_dang_nhap.trim(),
    email: email ? email.trim() : null,
    so_dien_thoai: so_dien_thoai.trim(),
  });

  if (!result) {
    throw new Error("Không tìm thấy tài khoản Admin đang hoạt động.");
  }

  return result;
};

const changeAdminPassword = async (
  accountId,
  { current_password, new_password, confirm_password }
) => {
  const parsedId = Number(accountId);

  // Kiểm tra ID tài khoản
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID tài khoản không hợp lệ.");
  }

  // Kiểm tra dữ liệu đầu vào
  if (!current_password || !new_password || !confirm_password) {
    throw new Error("Vui lòng nhập đầy đủ thông tin mật khẩu.");
  }

  if (
    typeof current_password !== "string" ||
    typeof new_password !== "string" ||
    typeof confirm_password !== "string"
  ) {
    throw new Error("Dữ liệu mật khẩu không hợp lệ.");
  }

  // Kiểm tra độ dài mật khẩu mới
  if (new_password.length < 8) {
    throw new Error("Mật khẩu mới phải có ít nhất 8 ký tự.");
  }

  // Kiểm tra mật khẩu xác nhận
  if (new_password !== confirm_password) {
    throw new Error("Mật khẩu xác nhận không khớp.");
  }

  // Không cho phép dùng lại mật khẩu hiện tại
  if (current_password === new_password) {
    throw new Error("Mật khẩu mới phải khác mật khẩu hiện tại.");
  }

  // Lấy mật khẩu hiện tại từ database
  const admin = await adminProfileRepository.getAdminPassword(parsedId);

  if (!admin) {
    throw new Error("Không tìm thấy tài khoản Admin đang hoạt động.");
  }

  // Xác thực mật khẩu hiện tại
  const isPasswordValid = await bcrypt.compare(
    current_password,
    admin.mat_khau_hash
  );

  if (!isPasswordValid) {
    throw new Error("Mật khẩu hiện tại không chính xác.");
  }

  // Mã hóa mật khẩu mới
  const newPasswordHash = await bcrypt.hash(new_password, 10);

  // Cập nhật database
  const result = await adminProfileRepository.updateAdminPassword(
    parsedId,
    newPasswordHash
  );

  if (!result) {
    throw new Error("Không thể cập nhật mật khẩu Admin.");
  }

  return result;
};

module.exports = {
  updateAdminProfile,
  changeAdminPassword,
};
