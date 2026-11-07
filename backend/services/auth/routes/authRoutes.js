import express from "express";
import { login, logout,deductCredits,addCredits } from "../controllers/auth.controller.js";

const router = express.Router();

router.post("/login", login);
router.post("/logout", logout);
router.get("/logout", logout);
router.post("/user/deduct-credits", deductCredits);
router.post("/user/add-credits", addCredits);
export default router;