import express from "express";
import dotenv from "dotenv";
import cors from "cors";
import morgan from "morgan";

import { connectMongo } from "./config/mongo.js";

import searchRoutes from "./routes/searchRoutes.js";
import accuracyRoutes from "./routes/accuracyRoutes.js";

dotenv.config();
const app = express();
app.use(cors());
app.use(express.json());
app.use(morgan("dev"))

connectMongo();

app.use("/api/v1/search", searchRoutes);
app.use("/api/v1/accuracy", accuracyRoutes);

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Server running on port ${PORT}`));