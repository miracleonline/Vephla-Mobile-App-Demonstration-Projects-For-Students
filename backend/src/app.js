import express from "express";
import cors from "cors";
import helmet from "helmet";

import healthRoutes from "./routes/healthRoutes.js";
import authRoutes from "./routes/authRoutes.js";

import { errorHandler } from "./middleware/errorMiddleware.js";

const app = express();

app.use(helmet());

// This is suitable for development.
// Restrict browser origins when preparing production deployment.
app.use(cors());

app.use(express.json({ limit: "20kb" }));

// Existing health endpoint.
app.use("/api/health", healthRoutes);

// Authentication endpoints.
app.use("/api/auth", authRoutes);

// Centralized error handling must come after the routes.
app.use(errorHandler);

export default app;