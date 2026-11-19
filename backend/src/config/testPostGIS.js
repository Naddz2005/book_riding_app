require("dotenv").config();

const { pool } = require("./db");

const testPostGIS = async () => {
  try {
    const result = await pool.query(`
            SELECT
                PostGIS_Version() AS postgis_version,
                ST_Distance(
                    ST_SetSRID(
                        ST_MakePoint(105.8342, 21.0278), 4326
                    )::geography,
                    ST_SetSRID(
                        ST_MakePoint(105.8380, 21.0300), 4326
                    )::geography
                ) AS distance_meters;
        `);

    console.log("PostGIS hoạt động thành công!");
    console.log("Version:", result.rows[0].postgis_version);
    console.log(
      "Khoảng cách:",
      Number(result.rows[0].distance_meters).toFixed(2),
      "mét"
    );
  } catch (error) {
    console.error("Lỗi PostGIS:", error.message);
  } finally {
    await pool.end();
  }
};

testPostGIS();
