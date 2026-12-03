const { pool } = require("../config/db");

// Lấy các số liệu tổng quan Dashboard
const getOverview = async () => {
  const query = `
    SELECT
      (SELECT COUNT(*) FROM tai_khoan) AS total_accounts,

      (SELECT COUNT(*) FROM khach_hang) AS total_customers,

      (SELECT COUNT(*) FROM tai_xe) AS total_drivers,

      (
        SELECT COUNT(*)
        FROM tai_xe
        WHERE dang_online = TRUE
      ) AS online_drivers,

      (SELECT COUNT(*) FROM don_dich_vu) AS total_orders,

      (
        SELECT COUNT(*)
        FROM don_dich_vu
        WHERE trang_thai = 'COMPLETED'
      ) AS completed_orders,

      (
        SELECT COUNT(*)
        FROM don_dich_vu
        WHERE trang_thai = 'CANCELLED'
      ) AS cancelled_orders,

      (
        SELECT COALESCE(SUM(so_tien), 0)
        FROM thanh_toan
        WHERE trang_thai = 'PAID'
      ) AS total_revenue
  `;

  const result = await pool.query(query);

  return result.rows[0];
};

module.exports = {
  getOverview,
};
