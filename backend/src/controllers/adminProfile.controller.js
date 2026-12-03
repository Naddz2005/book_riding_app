const adminProfileService = require("../services/adminProfile.service");

// Cập nhật thông tin cá nhân Admin
const updateAdminProfile = async (req, res) => {
  try {
    const result = await adminProfileService.updateAdminProfile(
      req.user.tai_khoan_id,
      req.body
    );

    return res.status(200).json({
      success: true,
      message: "Cập nhật thông tin Admin thành công.",
      data: {
        admin: result,
      },
    });
  } catch (error) {
    console.error("Update Admin profile error:", error.message);

    // Xác định mã trạng thái HTTP
    let statusCode = 400;

    if (error.message === "Không tìm thấy tài khoản Admin đang hoạt động.") {
      statusCode = 404;
    }

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

const changeAdminPassword = async (req, res) => {
  try {
    const result = await adminProfileService.changeAdminPassword(
      req.user.tai_khoan_id,
      req.body
    );

    return res.status(200).json({
      success: true,
      message: "Đổi mật khẩu Admin thành công.",
      data: {
        admin: result,
      },
    });
  } catch (error) {
    console.error("Change Admin password error:", error.message);

    let statusCode = 400;

    if (error.message === "Không tìm thấy tài khoản Admin đang hoạt động.") {
      statusCode = 404;
    }

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

module.exports = {
  updateAdminProfile,
  changeAdminPassword,
};
