const accountService = require("../services/account.service");

// Lấy danh sách tài khoản
const getAccounts = async (req, res) => {
  try {
    const result = await accountService.getAccounts(req.query);

    return res.status(200).json({
      success: true,
      message: "Lấy danh sách tài khoản thành công.",
      data: result,
    });
  } catch (error) {
    console.error("Get accounts error:", error.message);

    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

const getAccountById = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await accountService.getAccountById(id);

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin tài khoản thành công.",
      data: result,
    });
  } catch (error) {
    console.error("Get account detail error:", error.message);

    const statusCode =
      error.message === "Không tìm thấy tài khoản." ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

const updateAccountStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const result = await accountService.updateAccountStatus(
      id,
      req.user.tai_khoan_id,
      status
    );

    return res.status(200).json({
      success: true,
      message:
        status === "LOCKED"
          ? "Khóa tài khoản thành công."
          : "Mở khóa tài khoản thành công.",
      data: result,
    });
  } catch (error) {
    console.error("Update account status error:", error.message);

    let statusCode = 400;

    if (error.message === "Không tìm thấy tài khoản.") {
      statusCode = 404;
    }

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

module.exports = {
  getAccounts,
  getAccountById,
  updateAccountStatus,
};
