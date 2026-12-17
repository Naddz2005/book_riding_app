const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");

const passengerAuthRepository = require("../repositories/passengerAuth.repository");

// Tạo lỗi có HTTP status
const createError = (message, statusCode = 400) => {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
};

// Kiểm tra dữ liệu đăng ký
const validateRegisterData = ({
  ten_dang_nhap,
  email,
  so_dien_thoai,
  mat_khau,
  ho_ten,
  ngay_sinh,
  gioi_tinh,
}) => {
  if (!ten_dang_nhap || !so_dien_thoai || !mat_khau || !ho_ten) {
    throw createError("Vui lòng nhập đầy đủ thông tin bắt buộc.");
  }

  if (ten_dang_nhap.length < 3 || ten_dang_nhap.length > 50) {
    throw createError("Tên đăng nhập phải từ 3 đến 50 ký tự.");
  }

  if (email && email.length > 100) {
    throw createError("Email không được vượt quá 100 ký tự.");
  }

  if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    throw createError("Địa chỉ email không hợp lệ.");
  }

  if (so_dien_thoai.length > 15) {
    throw createError("Số điện thoại không được vượt quá 15 ký tự.");
  }

  if (!/^\+?[0-9]{8,15}$/.test(so_dien_thoai)) {
    throw createError("Số điện thoại không hợp lệ.");
  }

  if (mat_khau.length < 8) {
    throw createError("Mật khẩu phải có ít nhất 8 ký tự.");
  }

  if (Buffer.byteLength(mat_khau, "utf8") > 72) {
    throw createError("Mật khẩu không được vượt quá 72 byte.");
  }

  if (ho_ten.length > 100) {
    throw createError("Họ tên không được vượt quá 100 ký tự.");
  }

  if (gioi_tinh && !["NAM", "NU", "KHAC"].includes(gioi_tinh)) {
    throw createError("Giới tính không hợp lệ.");
  }

  if (ngay_sinh) {
    const validDate =
      /^\d{4}-\d{2}-\d{2}$/.test(ngay_sinh) &&
      !Number.isNaN(Date.parse(`${ngay_sinh}T00:00:00Z`)) &&
      new Date(`${ngay_sinh}T00:00:00Z`).toISOString().startsWith(ngay_sinh);

    if (!validDate) {
      throw createError("Ngày sinh không hợp lệ. Định dạng YYYY-MM-DD.");
    }
  }
};

// Tạo JWT cho Passenger
const generatePassengerToken = (account) => {
  if (!process.env.JWT_SECRET) {
    throw createError("JWT_SECRET chưa được cấu hình.", 500);
  }

  return jwt.sign(
    {
      role: account.vai_tro,
    },
    process.env.JWT_SECRET,
    {
      subject: String(account.tai_khoan_id),
      expiresIn: "1d",
    }
  );
};

// Đăng ký Passenger
const registerPassenger = async (data) => {
  const ten_dang_nhap = data.ten_dang_nhap?.trim().toLowerCase();
  const email = data.email?.trim().toLowerCase() || null;
  const so_dien_thoai = data.so_dien_thoai?.trim();
  const ho_ten = data.ho_ten?.trim();
  const mat_khau = data.mat_khau;

  const ngay_sinh = data.ngay_sinh || null;
  const gioi_tinh = data.gioi_tinh || null;
  const anh_dai_dien = data.anh_dai_dien?.trim() || null;

  validateRegisterData({
    ten_dang_nhap,
    email,
    so_dien_thoai,
    mat_khau,
    ho_ten,
    ngay_sinh,
    gioi_tinh,
  });

  if (!process.env.JWT_SECRET) {
    throw createError("JWT_SECRET chưa được cấu hình.", 500);
  }

  // Kiểm tra dữ liệu trùng lặp
  const existingAccount = await passengerAuthRepository.findExistingAccount({
    ten_dang_nhap,
    email,
    so_dien_thoai,
  });

  if (existingAccount.length > 0) {
    if (
      existingAccount.some(
        (account) => account.ten_dang_nhap.toLowerCase() === ten_dang_nhap
      )
    ) {
      throw createError("Tên đăng nhập đã được sử dụng.", 409);
    }

    if (
      email &&
      existingAccount.some((account) => account.email?.toLowerCase() === email)
    ) {
      throw createError("Email đã được sử dụng.", 409);
    }

    if (
      existingAccount.some((account) => account.so_dien_thoai === so_dien_thoai)
    ) {
      throw createError("Số điện thoại đã được sử dụng.", 409);
    }
  }

  // Mã hóa mật khẩu
  const mat_khau_hash = await bcrypt.hash(mat_khau, 10);

  try {
    const result = await passengerAuthRepository.registerPassenger({
      ten_dang_nhap,
      email,
      so_dien_thoai,
      mat_khau_hash,
      ho_ten,
      ngay_sinh,
      gioi_tinh,
      anh_dai_dien,
    });

    // Tạo JWT sau khi đăng ký thành công
    const token = generatePassengerToken(result.account);

    const passenger = await passengerAuthRepository.getPassengerByAccountId(
      result.account.tai_khoan_id
    );

    return {
      token,
      passenger,
    };
  } catch (error) {
    // Xử lý trường hợp hai request đăng ký đồng thời
    if (error.code === "23505") {
      const constraint = error.constraint || "";

      if (constraint.includes("ten_dang_nhap")) {
        throw createError("Tên đăng nhập đã được sử dụng.", 409);
      }

      if (constraint.includes("email")) {
        throw createError("Email đã được sử dụng.", 409);
      }

      if (constraint.includes("so_dien_thoai")) {
        throw createError("Số điện thoại đã được sử dụng.", 409);
      }
    }

    throw error;
  }
};

// Đăng nhập Passenger
const loginPassenger = async ({ identifier, password }) => {
  if (
    typeof identifier !== "string" ||
    typeof password !== "string" ||
    !identifier.trim() ||
    !password
  ) {
    throw createError("Vui lòng nhập tên đăng nhập/email và mật khẩu.");
  }

  const normalizedIdentifier = identifier.trim().toLowerCase();

  const account = await passengerAuthRepository.findAccountByIdentifier(
    normalizedIdentifier
  );

  if (!account) {
    throw createError("Thông tin đăng nhập không chính xác.", 401);
  }

  if (account.trang_thai !== "ACTIVE") {
    throw createError("Tài khoản hiện không thể đăng nhập.", 403);
  }

  const isPasswordValid = await bcrypt.compare(password, account.mat_khau_hash);

  if (!isPasswordValid) {
    throw createError("Thông tin đăng nhập không chính xác.", 401);
  }

  const token = generatePassengerToken(account);

  const passenger = await passengerAuthRepository.getPassengerByAccountId(
    account.tai_khoan_id
  );

  if (!passenger) {
    throw createError("Không tìm thấy hồ sơ khách hàng.", 404);
  }

  return {
    token,
    passenger,
  };
};

// Lấy thông tin Passenger hiện tại
const getMyProfile = async (accountId) => {
  const passenger = await passengerAuthRepository.getPassengerByAccountId(
    accountId
  );

  if (!passenger) {
    throw createError("Không tìm thấy hồ sơ khách hàng.", 404);
  }

  if (passenger.trang_thai !== "ACTIVE") {
    throw createError("Tài khoản hiện không thể truy cập.", 403);
  }

  return passenger;
};

// Kiểm tra và cập nhật hồ sơ Passenger
const updateMyProfile = async (accountId, data) => {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw createError("Dữ liệu hồ sơ không hợp lệ.");
  }

  if (
    (data.email != null && typeof data.email !== "string") ||
    (data.so_dien_thoai != null && typeof data.so_dien_thoai !== "string") ||
    (data.ho_ten != null && typeof data.ho_ten !== "string") ||
    (data.ngay_sinh != null && typeof data.ngay_sinh !== "string") ||
    (data.gioi_tinh != null && typeof data.gioi_tinh !== "string") ||
    (data.anh_dai_dien != null && typeof data.anh_dai_dien !== "string")
  ) {
    throw createError("Kiểu dữ liệu hồ sơ không hợp lệ.");
  }
  const email = data.email?.trim().toLowerCase() || null;
  const so_dien_thoai = data.so_dien_thoai?.trim();
  const ho_ten = data.ho_ten?.trim();
  const ngay_sinh = data.ngay_sinh || null;
  const gioi_tinh = data.gioi_tinh || null;
  const anh_dai_dien = data.anh_dai_dien?.trim() || null;

  // Kiểm tra trường bắt buộc
  if (!ho_ten || !so_dien_thoai) {
    throw createError("Vui lòng nhập đầy đủ họ tên và số điện thoại.");
  }

  if (ho_ten.length > 100) {
    throw createError("Họ tên không được vượt quá 100 ký tự.");
  }

  // Kiểm tra email
  if (email) {
    if (email.length > 100) {
      throw createError("Email không được vượt quá 100 ký tự.");
    }

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      throw createError("Địa chỉ email không hợp lệ.");
    }
  }

  // Kiểm tra số điện thoại
  if (so_dien_thoai.length > 15 || !/^\+?[0-9]{8,15}$/.test(so_dien_thoai)) {
    throw createError("Số điện thoại không hợp lệ.");
  }

  // Kiểm tra ngày sinh
  if (ngay_sinh) {
    const validDate =
      typeof ngay_sinh === "string" &&
      /^\d{4}-\d{2}-\d{2}$/.test(ngay_sinh) &&
      !Number.isNaN(Date.parse(`${ngay_sinh}T00:00:00Z`)) &&
      new Date(`${ngay_sinh}T00:00:00Z`).toISOString().startsWith(ngay_sinh);

    if (!validDate) {
      throw createError("Ngày sinh không hợp lệ. Định dạng YYYY-MM-DD.");
    }

    if (ngay_sinh > new Date().toISOString().slice(0, 10)) {
      throw createError("Ngày sinh không được ở tương lai.");
    }
  }

  // Kiểm tra giới tính
  if (gioi_tinh && !["NAM", "NU", "KHAC"].includes(gioi_tinh)) {
    throw createError("Giới tính không hợp lệ.");
  }

  // Kiểm tra ảnh đại diện
  if (anh_dai_dien && typeof anh_dai_dien !== "string") {
    throw createError("Ảnh đại diện không hợp lệ.");
  }

  try {
    return await passengerAuthRepository.updatePassengerProfile(accountId, {
      email,
      so_dien_thoai,
      ho_ten,
      ngay_sinh,
      gioi_tinh,
      anh_dai_dien,
    });
  } catch (error) {
    // Xử lý trùng dữ liệu theo UNIQUE constraint của PostgreSQL
    if (error.code === "23505") {
      if (error.constraint === "tai_khoan_email_key") {
        throw createError("Email đã được tài khoản khác sử dụng.", 409);
      }

      if (error.constraint === "tai_khoan_so_dien_thoai_key") {
        throw createError("Số điện thoại đã được tài khoản khác sử dụng.", 409);
      }
    }

    throw error;
  }
};

module.exports = {
  registerPassenger,
  loginPassenger,
  getMyProfile,
  updateMyProfile,
};
