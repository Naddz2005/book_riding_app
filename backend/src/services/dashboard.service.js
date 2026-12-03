// Repository trả dữ liệu trực tiếp từ PostgreSQL. Một số kiểu dữ liệu như COUNT(*) và SUM() được thư viện pg trả về dưới dạng chuỗi. Service chuyển chúng thành kiểu Number để Flutter dễ dàng sử dụng
const dashboardRepository = require("../repositories/dashboard.repository");

// Lấy dữ liệu tổng quan Dashboard
const getOverview = async () => {
  const data = await dashboardRepository.getOverview();

  return {
    total_accounts: Number(data.total_accounts),
    total_customers: Number(data.total_customers),
    total_drivers: Number(data.total_drivers),
    online_drivers: Number(data.online_drivers),
    total_orders: Number(data.total_orders),
    completed_orders: Number(data.completed_orders),
    cancelled_orders: Number(data.cancelled_orders),
    total_revenue: Number(data.total_revenue),
  };
};

module.exports = {
  getOverview,
};
