const serviceService = require("../services/service.service");

// GET: Lấy danh sách dịch vụ
const getServices = async (req, res) => {
  try {
    const result = await serviceService.getServices(req.query);

    return res.status(200).json({
      success: true,
      message: "Lấy danh sách dịch vụ thành công.",
      data: result,
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

// GET: Xem chi tiết dịch vụ
const getServiceById = async (req, res) => {
  try {
    const service = await serviceService.getServiceById(req.params.id);

    return res.status(200).json({
      success: true,
      message: "Lấy thông tin dịch vụ thành công.",
      data: service,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// POST: Thêm dịch vụ mới
const createService = async (req, res) => {
  try {
    const service = await serviceService.createService(req.body);

    return res.status(201).json({
      success: true,
      message: "Thêm dịch vụ thành công.",
      data: service,
    });
  } catch (error) {
    return res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

// PUT: Cập nhật thông tin dịch vụ
const updateService = async (req, res) => {
  try {
    const service = await serviceService.updateService(req.params.id, req.body);

    return res.status(200).json({
      success: true,
      message: "Cập nhật dịch vụ thành công.",
      data: service,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

// PATCH: Bật / tắt dịch vụ
const updateServiceStatus = async (req, res) => {
  try {
    const { trang_thai } = req.body;

    const service = await serviceService.updateServiceStatus(
      req.params.id,
      trang_thai
    );

    return res.status(200).json({
      success: true,
      message: "Cập nhật trạng thái dịch vụ thành công.",
      data: service,
    });
  } catch (error) {
    const statusCode = error.message.includes("Không tìm thấy") ? 404 : 400;

    return res.status(statusCode).json({
      success: false,
      message: error.message,
    });
  }
};

module.exports = {
  getServices,
  getServiceById,
  createService,
  updateService,
  updateServiceStatus,
};
