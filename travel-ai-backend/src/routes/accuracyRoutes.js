import express from "express";
import {
  getProfile,
  evaluatePersonalController,
  recordFeedback,
} from "../controllers/accuracyController.js";

const router = express.Router();

// route to get the user profile that will be used to get personalizedThreshold and for Learning Engine
router.get("/profile/:userId", getProfile); // GET /api/v1/accuracy/profile/u_123

// endpoint to get the ai score of results basic search
router.post("/evaluate-personal", evaluatePersonalController); // POST /api/v1/accuracy/evaluate-personal

// route to update the personalizedThreshold through learning engine
router.post("/feedback", recordFeedback); // POST /api/v1/accuracy/feedback

export default router;
