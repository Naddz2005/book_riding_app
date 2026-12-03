const accountRepository = require("../repositories/account.repository");

const getAccounts = async (query) => {
  const { keyword = "", role = "", status = "", page = 1, limit = 10 } = query;

  // Kiểm tra vai trò hợp lệ
  const validRoles = ["ADMIN", "PASSENGER", "DRIVER"];

  if (role && !validRoles.includes(role)) {
    throw new Error("Vai trò tài khoản không hợp lệ.");
  }

  // Kiểm tra trạng thái hợp lệ
  const validStatuses = ["ACTIVE", "LOCKED", "PENDING"];

  if (status && !validStatuses.includes(status)) {
    throw new Error("Trạng thái tài khoản không hợp lệ.");
  }

  // Kiểm tra phân trang
  const parsedPage = Number(page);
  const parsedLimit = Number(limit);

  if (
    !Number.isInteger(parsedPage) ||
    parsedPage < 1 ||
    !Number.isInteger(parsedLimit) ||
    parsedLimit < 1 ||
    parsedLimit > 100
  ) {
    throw new Error("Thông tin phân trang không hợp lệ.");
  }

  const result = await accountRepository.getAccounts({
    keyword: keyword.trim(),
    role,
    status,
    limit: parsedLimit,
    offset: (parsedPage - 1) * parsedLimit,
  });

  return {
    accounts: result.accounts,
    pagination: {
      page: parsedPage,
      limit: parsedLimit,
      total: result.total,
      totalPages: Math.ceil(result.total / parsedLimit),
    },
  };
};

const getAccountById = async (accountId) => {
  const parsedId = Number(accountId);

  // Kiểm tra ID tài khoản
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID tài khoản không hợp lệ.");
  }

  const account = await accountRepository.getAccountById(parsedId);

  // Kiểm tra tài khoản tồn tại
  if (!account) {
    throw new Error("Không tìm thấy tài khoản.");
  }

  // Tách thông tin hồ sơ theo vai trò
  let profile = null;

  if (account.vai_tro === "PASSENGER") {
    profile = {
      khach_hang_id: account.khach_hang_id,
      ho_ten: account.ten_khach_hang,
      ngay_sinh: account.ngay_sinh,
      gioi_tinh: account.gioi_tinh,
      anh_dai_dien: account.anh_dai_dien_khach_hang,
    };
  } else if (account.vai_tro === "DRIVER") {
    profile = {
      tai_xe_id: account.tai_xe_id,
      ho_ten: account.ten_tai_xe,
      so_giay_phep_lai_xe: account.so_giay_phep_lai_xe,
      trang_thai_ho_so: account.trang_thai_ho_so,
      dang_online: account.dang_online,
      dang_nhan_chuyen: account.dang_nhan_chuyen,
      tong_chuyen_thanh_cong: account.tong_chuyen_thanh_cong,
      diem_danh_gia: account.diem_danh_gia,
    };
  }

  // Trả về thông tin tài khoản và hồ sơ
  const {
    khach_hang_id,
    ten_khach_hang,
    ngay_sinh,
    gioi_tinh,
    anh_dai_dien_khach_hang,
    tai_xe_id,
    ten_tai_xe,
    so_giay_phep_lai_xe,
    trang_thai_ho_so,
    dang_online,
    dang_nhan_chuyen,
    tong_chuyen_thanh_cong,
    diem_danh_gia,
    ...accountInfo
  } = account;

  return {
    ...accountInfo,
    profile,
  };
};

const updateAccountStatus = async (accountId, adminId, newStatus) => {
  const parsedId = Number(accountId);

  // Kiểm tra ID tài khoản
  if (!Number.isSafeInteger(parsedId) || parsedId <= 0) {
    throw new Error("ID tài khoản không hợp lệ.");
  }

  // Chỉ chấp nhận hai trạng thái này
  if (!["ACTIVE", "LOCKED"].includes(newStatus)) {
    throw new Error("Trạng thái tài khoản không hợp lệ.");
  }

  // Không cho Admin tự thay đổi trạng thái tài khoản của mình
  if (String(parsedId) === String(adminId)) {
    throw new Error(
      "Bạn không thể tự khóa hoặc thay đổi trạng thái tài khoản của mình."
    );
  }

  // Kiểm tra tài khoản tồn tại
  const account = await accountRepository.findAccountById(parsedId);

  if (!account) {
    throw new Error("Không tìm thấy tài khoản.");
  }

  // Không cho phép thay đổi tài khoản Admin khác
  if (account.vai_tro === "ADMIN") {
    throw new Error("Không thể thay đổi trạng thái tài khoản Admin khác.");
  }

  // Kiểm tra trạng thái hiện tại
  if (account.trang_thai === newStatus) {
    throw new Error(
      newStatus === "LOCKED"
        ? "Tài khoản hiện đã bị khóa."
        : "Tài khoản hiện đang hoạt động."
    );
  }

  // Chỉ cho phép chuyển đổi ACTIVE <-> LOCKED
  if (!["ACTIVE", "LOCKED"].includes(account.trang_thai)) {
    throw new Error("Không thể thay đổi trạng thái của tài khoản này.");
  }

  return await accountRepository.updateAccountStatus(parsedId, newStatus);
};

module.exports = {
  getAccounts,
  getAccountById,
  updateAccountStatus,
};
