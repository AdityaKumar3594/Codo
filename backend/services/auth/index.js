import express from "express";
import dotenv from "dotenv";
import connectDB  from "./config/db.js";
import router from "./routes/authRoutes.js";


import cookieParser from "cookie-parser";

dotenv.config();

const app = express();
app.set("trust proxy", 1);
const PORT = process.env.PORT || 8001;

app.use(express.json());
app.use(cookieParser());

app.use("/",router)


app.get("/", (req, res) => {
  res.json({message:"Auth service is running"} );
});

connectDB();

app.listen(PORT, () => {  
  console.log(`Auth service running on port ${PORT}`);
});
