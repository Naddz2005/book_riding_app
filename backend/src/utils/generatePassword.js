const bcrypt = require("bcrypt");
const readline = require("readline");

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
  terminal: true,
});

rl.question("Nhap mat khau Admin: ", async (password) => {
  try {
    if (!password || password.length < 8) {
      console.log("Mat khau phai co it nhat 8 ky tu.");
      return;
    }

    const hash = await bcrypt.hash(password, 10);

    console.log("\nBCrypt hash:");
    console.log(hash);
  } catch (error) {
    console.error("Loi:", error.message);
  } finally {
    rl.close();
  }
});
