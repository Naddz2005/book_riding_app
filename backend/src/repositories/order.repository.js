const { pool } = require("../config/db");

// Các bảng dùng chung để truy vấn đơn hàng
const orderJoins = `
  FROM don_dich_vu ddv
  INNER JOIN khach_hang kh
    ON ddv.khach_hang_id = kh.khach_hang_id
  INNER JOIN tai_khoan tk_kh
    ON kh.tai_khoan_id = tk_kh.tai_khoan_id
  LEFT JOIN tai_xe tx
    ON ddv.tai_xe_id = tx.tai_xe_id
  LEFT JOIN tai_khoan tk_tx
    ON tx.tai_khoan_id = tk_tx.tai_khoan_id
  INNER JOIN loai_dich_vu ldv
    ON ddv.loai_dich_vu_id = ldv.loai_dich_vu_id
  LEFT JOIN don_food df
    ON ddv.don_dich_vu_id = df.don_dich_vu_id
`;

// Các điều kiện lọc đơn hàng
const buildOrderConditions = ({ keyword, status, serviceCode }) => {
  const conditions = [];
  const values = [];

  if (keyword) {
    values.push(`%${keyword}%`);
    conditions.push(`
      (
        ddv.ma_don ILIKE $${values.length}
        OR kh.ho_ten ILIKE $${values.length}
        OR tk_kh.so_dien_thoai ILIKE $${values.length}
        OR tx.ho_ten ILIKE $${values.length}
        OR tk_tx.so_dien_thoai ILIKE $${values.length}
      )
    `);
  }

  if (status) {
    values.push(status);
    conditions.push(`ddv.trang_thai = $${values.length}`);
  }

  if (serviceCode) {
    values.push(serviceCode);
    conditions.push(`ldv.ma_dich_vu = $${values.length}`);
  }

  return {
    whereClause: conditions.length ? `WHERE ${conditions.join(" AND ")}` : "",
    values,
  };
};

// Các trường thông tin chung của đơn hàng
const orderSelect = `
  SELECT
    ddv.don_dich_vu_id,
    ddv.ma_don,
    ddv.trang_thai,

    ddv.khach_hang_id,
    kh.ho_ten AS ten_khach_hang,
    tk_kh.so_dien_thoai AS sdt_khach_hang,
    tk_kh.email AS email_khach_hang,

    ddv.tai_xe_id,
    tx.ho_ten AS ten_tai_xe,
    tk_tx.so_dien_thoai AS sdt_tai_xe,

    ldv.loai_dich_vu_id,
    ldv.ma_dich_vu,
    ldv.ten_dich_vu,

    ddv.dia_chi_don,
    ddv.dia_chi_den,
    ddv.khoang_cach_km,

    ddv.gia_co_ban,
    ddv.gia_moi_km,
    ddv.phi_dich_vu,
    ddv.tong_tien,

    ddv.nguoi_huy_id,
    ddv.ly_do_huy,
    ddv.thoi_gian_huy,

    ddv.thoi_gian_dat,
    ddv.thoi_gian_nhan,
    ddv.thoi_gian_bat_dau,
    ddv.thoi_gian_hoan_thanh,

    df.nha_hang_id,
    df.tam_tinh AS tam_tinh_food,
    df.trang_thai_nha_hang,

    COALESCE(
      (
        SELECT json_agg(
          json_build_object(
            'thanh_toan_id', tt.thanh_toan_id,
            'phuong_thuc', tt.phuong_thuc,
            'so_tien', tt.so_tien,
            'trang_thai', tt.trang_thai,
            'ma_giao_dich_ngoai', tt.ma_giao_dich_ngoai,
            'thoi_gian_thanh_toan', tt.thoi_gian_thanh_toan,
            'ngay_tao', tt.ngay_tao
          )
          ORDER BY tt.ngay_tao DESC
        )
        FROM thanh_toan tt
        WHERE tt.don_dich_vu_id = ddv.don_dich_vu_id
      ),
      '[]'::json
    ) AS thanh_toan
`;

// Lấy danh sách đơn hàng
const getOrders = async ({ keyword, status, serviceCode, limit, offset }) => {
  const { whereClause, values } = buildOrderConditions({
    keyword,
    status,
    serviceCode,
  });

  // Đếm tổng số đơn hàng thỏa mãn điều kiện
  const countQuery = `
    SELECT COUNT(*) AS total
    ${orderJoins}
    ${whereClause}
  `;

  const countResult = await pool.query(countQuery, values);

  // Lấy danh sách đơn hàng có phân trang
  const dataQuery = `
    ${orderSelect}
    ${orderJoins}
    ${whereClause}
    ORDER BY ddv.thoi_gian_dat DESC
    LIMIT $${values.length + 1}
    OFFSET $${values.length + 2}
  `;

  const dataValues = [...values, limit, offset];

  const dataResult = await pool.query(dataQuery, dataValues);

  return {
    total: Number(countResult.rows[0].total),
    orders: dataResult.rows,
  };
};

// Lấy chi tiết đơn hàng
const getOrderById = async (orderId) => {
  const query = `
    ${orderSelect}
    ${orderJoins}
    WHERE ddv.don_dich_vu_id = $1
  `;

  const result = await pool.query(query, [orderId]);

  return result.rows[0] || null;
};

module.exports = {
  getOrders,
  getOrderById,
};
