import "dotenv/config";

import app from "./app.js";
import { connectDB } from "./config/db.js";

const PORT = process.env.PORT || 5000;

async function startServer() {
  await connectDB();

  app.listen(PORT, () => {
    console.log(
      `TaskFlow API running on port ${PORT}`
    );
  });
}

startServer().catch((error) => {
  console.error(
    "Failed to start TaskFlow backend:",
    error.message
  );

  process.exit(1);
});