const passengerAuthService = require("../services/passengerAuth.service");

// Đăng ký Passenger
const register = async (req, res) => {
  try {
    const result = await passengerAuthService.registerPassenger(req.body);

    return res.status(201).json({
      success: true,
      message: "Đăng ký tài khoản thành công.",
      data: result,
    });
  } catch (error) {
    console.error("Passenger register error:", error);

    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.statusCode
        ? error.message
        : "Đã xảy ra lỗi khi đăng ký tài khoản.",
    });
  }
};

// Đăng nhập Passenger
const login = async (req, res) => {
  try {
    const result = await passengerAuthService.loginPassenger(req.body);

    return res.status(200).json({
      success: true,
      message: "Đăng nhập thành công.",
      data: result,
    });
  } catch (error) {
    console.error("Passenger login error:", error);

    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.statusCode
        ? error.message
        : "Đã xảy ra lỗi khi đăng nhập.",
    });
  }
};

// Lấy thông tin Passenger hiện tại
const getMe = async (req, res) => {
  try {
    const passenger = await passengerAuthService.getMyProfile(
      req.user.tai_khoan_id
    );

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin tài khoản thành công.",
      data: passenger,
    });
  } catch (error) {
    console.error("Passenger get profile error:", error);

    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.statusCode
        ? error.message
        : "Đã xảy ra lỗi khi lấy thông tin tài khoản.",
    });
  }
};

module.exports = {
  register,
  login,
  getMe,
};
