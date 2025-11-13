import mongoose from "mongoose";

const StatsSchema = new mongoose.Schema({
  meanScore: { type: Number, default: 80 },
  rejectRate: { type: Number, default: 0.15 },
  totalSeen: { type: Number, default: 0 },
  totalAccepted: { type: Number, default: 0 },
}, { _id: false });

const UserAccuracyProfileSchema = new mongoose.Schema({
  userId: { type: String, required: true, unique: true, index: true },
  personalizedThreshold: { type: Number, default: 82 },
  stats: { type: StatsSchema, default: () => ({}) },
  updatedAt: { type: Date, default: Date.now }
});

export default mongoose.model("UserAccuracyProfile", UserAccuracyProfileSchema);
