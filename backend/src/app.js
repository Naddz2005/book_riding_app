const express = require("express");
const cors = require("cors");

const adminAuthRoutes = require("./routes/adminAuth.routes");
const dashboardRoutes = require("./routes/dashboard.routes");
const accountRoutes = require("./routes/account.routes");
const adminProfileRoutes = require("./routes/adminProfile.routes");
const driverRoutes = require("./routes/driver.routes");
const customerRoutes = require("./routes/customer.routes");
const serviceRoutes = require("./routes/service.routes");
const orderRoutes = require("./routes/order.routes");
const restaurantRoutes = require("./routes/restaurant.routes");
const foodCategoryRoutes = require("./routes/foodCategory.routes");
const menuItemRoutes = require("./routes/menuItem.routes");

const passengerAuthRoutes = require("./routes/passengerAuth.routes");

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// API kiểm tra server
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "Ride Booking Backend API is running!",
  });
});

// API kiểm tra trạng thái
app.get("/api/health", (req, res) => {
  res.json({
    success: true,
    message: "Server is healthy",
    timestamp: new Date(),
  });
});

// Admin Authentication Routes
app.use("/api/admin/auth", adminAuthRoutes);
app.use("/api/admin/dashboard", dashboardRoutes);
app.use("/api/admin/accounts", accountRoutes);
app.use("/api/admin/profile", adminProfileRoutes);
app.use("/api/admin/drivers", driverRoutes);
app.use("/api/admin/customers", customerRoutes);
app.use("/api/admin/services", serviceRoutes);
app.use("/api/admin/orders", orderRoutes);
app.use("/api/admin/restaurants", restaurantRoutes);
app.use("/api/admin/food-categories", foodCategoryRoutes);
app.use("/api/admin/menu-items", menuItemRoutes);

app.use("/api/passenger/auth", passengerAuthRoutes);

module.exports = app;
