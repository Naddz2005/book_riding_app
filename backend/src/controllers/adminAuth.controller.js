const { loginAdmin } = require("../services/adminAuth.service");
const { pool } = require("../config/db");

// POST /api/admin/auth/login
const login = async (req, res) => {
  try {
    const { identifier, password } = req.body;

    const result = await loginAdmin({
      identifier,
      password,
    });

    return res.status(200).json({
      success: true,
      message: "Đăng nhập Admin thành công.",
      data: result,
    });
  } catch (error) {
    console.error("Admin login error:", error.message);

    return res.status(401).json({
      success: false,
      message: error.message,
    });
  }
};

// GET /api/admin/auth/me
const getMe = async (req, res) => {
  try {
    const result = await pool.query(
      `
        SELECT
          tai_khoan_id,
          ten_dang_nhap,
          email,
          so_dien_thoai,
          vai_tro,
          trang_thai,
          ngay_tao
        FROM tai_khoan
        WHERE tai_khoan_id = $1
          AND vai_tro = 'ADMIN'
          AND trang_thai = 'ACTIVE'
      `,
      [req.user.tai_khoan_id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Không tìm thấy tài khoản Admin.",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin Admin thành công.",
      data: {
        admin: result.rows[0],
      },
    });
  } catch (error) {
    console.error("Get Admin error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Không thể lấy thông tin Admin.",
    });
  }
};

module.exports = {
  login,
  getMe,
};
