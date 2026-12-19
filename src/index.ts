import express, { NextFunction, Request, Response } from "express";
import { Sequelize } from "sequelize";
import { logger} from "./middlewares/index.js"
import { sequelize } from "./config/db.js";
import productRoutes from "./routes/product.js"
import authRoutes from './routes/auth.js'
import taskRoutes from './routes/task.js'
import cors from "cors";

const app = express();
app.use(cors({ origin: process.env.CLIENT_URL, credentials: true }));

app.use(express.json())

app.use(logger)

app.use("/api/product/", productRoutes)
app.use("/api/auth", authRoutes)
app.use("/api/task", taskRoutes)



app.listen(5000, async  () => {
    
  try {
    await sequelize.authenticate()
    await sequelize.sync()
    console.log("Database connection successfully established")
  } catch (error:any) {
    console.log("There was an error connecting to the database" + error.message)
  }
  console.log("server is running");
});
