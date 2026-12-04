
const serviceRepository = require("../repositories/service.repository");

// Lấy danh sách dịch vụ
const getServices = async (query) => {
  const { keyword } = query;

  let status;

  if (query.status !== undefined && query.status !== "") {
    if (!["true", "false"].includes(query.status)) {
      throw new Error("Trạng thái dịch vụ không hợp lệ.");
    }

    status = query.status === "true";
  }

  const page = Number(query.page) || 1;
  const limit = Number(query.limit) || 10;

  if (!Number.isInteger(page) || page < 1) {
    throw new Error("Số trang phải là số nguyên dương.");
  }

  if (!Number.isInteger(limit) || limit < 1 || limit > 100) {
    throw new Error("Số lượng mỗi trang phải từ 1 đến 100.");
  }

  const offset = (page - 1) * limit;

  const result = await serviceRepository.getServices({
    keyword: keyword?.trim(),
    status,
    limit,
    offset,
  });

  return {
    total: result.total,
    page,
    limit,
    total_pages: Math.ceil(result.total / limit),
    services: result.services,
  };
};

// Xem chi tiết dịch vụ
const getServiceById = async (serviceId) => {
  const id = Number(serviceId);

  if (!Number.isSafeInteger(id) || id <= 0) {
    throw new Error("ID dịch vụ không hợp lệ.");
  }

  const service = await serviceRepository.getServiceById(id);

  if (!service) {
    throw new Error("Không tìm thấy dịch vụ.");
  }

  return service;
};

// Thêm dịch vụ mới
const createService = async (serviceData) => {
  const {
    ma_dich_vu,
    ten_dich_vu,
    mo_ta,
    gia_co_ban,
    gia_moi_km,
  } = serviceData;

  if (!ma_dich_vu || typeof ma_dich_vu !== "string") {
    throw new Error("Mã dịch vụ không được để trống.");
  }

  if (!ten_dich_vu || typeof ten_dich_vu !== "string") {
    throw new Error("Tên dịch vụ không được để trống.");
  }

  const serviceCode = ma_dich_vu.trim().toUpperCase();
  const serviceName = ten_dich_vu.trim();

  if (serviceCode.length > 20) {
    throw new Error("Mã dịch vụ không được vượt quá 20 ký tự.");
  }

  if (serviceName.length > 100) {
    throw new Error("Tên dịch vụ không được vượt quá 100 ký tự.");
  }

  if (
    mo_ta !== undefined &&
    mo_ta !== null &&
    typeof mo_ta !== "string"
  ) {
    throw new Error("Mô tả dịch vụ không hợp lệ.");
  }

  const basePrice = Number(gia_co_ban);
  const pricePerKm = Number(gia_moi_km);

  if (
    gia_co_ban === undefined ||
    gia_co_ban === null ||
    gia_co_ban === "" ||
    !Number.isFinite(basePrice) ||
    basePrice < 0
  ) {
    throw new Error("Giá cơ bản phải là số không âm.");
  }

  if (
    gia_moi_km === undefined ||
    gia_moi_km === null ||
    gia_moi_km === "" ||
    !Number.isFinite(pricePerKm) ||
    pricePerKm < 0
  ) {
    throw new Error("Giá mỗi kilomet phải là số không âm.");
  }

  const existingService =
    await serviceRepository.findServiceByCode(serviceCode);

  if (existingService) {
    throw new Error("Mã dịch vụ đã tồn tại.");
  }

  return await serviceRepository.createService({
    ma_dich_vu: serviceCode,
    ten_dich_vu: serviceName,
    mo_ta: mo_ta?.trim() || null,
    gia_co_ban: basePrice,
    gia_moi_km: pricePerKm,
  });
};

// Cập nhật thông tin dịch vụ
const updateService = async (serviceId, serviceData) => {
  const id = Number(serviceId);

  if (!Number.isSafeInteger(id) || id <= 0) {
    throw new Error("ID dịch vụ không hợp lệ.");
  }

  const {
    ten_dich_vu,
    mo_ta,
    gia_co_ban,
    gia_moi_km,
  } = serviceData;

  if (!ten_dich_vu || typeof ten_dich_vu !== "string") {
    throw new Error("Tên dịch vụ không được để trống.");
  }

  const serviceName = ten_dich_vu.trim();

  if (serviceName.length > 100) {
    throw new Error("Tên dịch vụ không được vượt quá 100 ký tự.");
  }

  if (
    mo_ta !== undefined &&
    mo_ta !== null &&
    typeof mo_ta !== "string"
  ) {
    throw new Error("Mô tả dịch vụ không hợp lệ.");
  }

  const basePrice = Number(gia_co_ban);
  const pricePerKm = Number(gia_moi_km);

  if (
    gia_co_ban === undefined ||
    gia_co_ban === null ||
    gia_co_ban === "" ||
    !Number.isFinite(basePrice) ||
    basePrice < 0
  ) {
    throw new Error("Giá cơ bản phải là số không âm.");
  }

  if (
    gia_moi_km === undefined ||
    gia_moi_km === null ||
    gia_moi_km === "" ||
    !Number.isFinite(pricePerKm) ||
    pricePerKm < 0
  ) {
    throw new Error("Giá mỗi kilomet phải là số không âm.");
  }

  const existingService =
    await serviceRepository.getServiceById(id);

  if (!existingService) {
    throw new Error("Không tìm thấy dịch vụ.");
  }

  return await serviceRepository.updateService(id, {
    ten_dich_vu: serviceName,
    mo_ta: mo_ta?.trim() || null,
    gia_co_ban: basePrice,
    gia_moi_km: pricePerKm,
  });
};

// Bật / tắt dịch vụ
const updateServiceStatus = async (serviceId, status) => {
  const id = Number(serviceId);

  if (!Number.isSafeInteger(id) || id <= 0) {
    throw new Error("ID dịch vụ không hợp lệ.");
  }

  if (typeof status !== "boolean") {
    throw new Error("Trạng thái phải là true hoặc false.");
  }

  const service = await serviceRepository.getServiceById(id);

  if (!service) {
    throw new Error("Không tìm thấy dịch vụ.");
  }

  if (service.trang_thai === status) {
    throw new Error(
      status
        ? "Dịch vụ đang ở trạng thái hoạt động."
        : "Dịch vụ đã ngừng hoạt động."
    );
  }

  return await serviceRepository.updateServiceStatus(id, status);
};

module.exports = {
  getServices,
  getServiceById,
  createService,
  updateService,
  updateServiceStatus,
};
