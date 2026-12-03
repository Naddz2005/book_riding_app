const authorizeRoles = (...allowedRoles) => {
  return (req, res, next) => {
    // Kiểm tra thông tin người dùng
    if (!req.user) {
      return res.status(401).json({
        success: false,
        message: "Bạn chưa được xác thực.",
      });
    }

    // Kiểm tra quyền truy cập
    if (!allowedRoles.includes(req.user.vai_tro)) {
      return res.status(403).json({
        success: false,
        message: "Bạn không có quyền truy cập tài nguyên này.",
      });
    }

    next();
  };
};

module.exports = {
  authorizeRoles,
};
