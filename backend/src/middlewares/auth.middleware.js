const jwt = require("jsonwebtoken");

// Kiểm tra JWT
const authenticateToken = (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;

    // Kiểm tra Authorization Header
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return res.status(401).json({
        success: false,
        message: "Bạn chưa đăng nhập hoặc thiếu token.",
      });
    }

    // Lấy token
    const token = authHeader.split(" ")[1];

    // Xác thực token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // Lưu thông tin người dùng vào request
    req.user = {
      tai_khoan_id: decoded.sub,
      vai_tro: decoded.role,
    };

    next();
  } catch (error) {
    return res.status(401).json({
      success: false,
      message: "Token không hợp lệ hoặc đã hết hạn.",
    });
  }
};

module.exports = {
  authenticateToken,
};
