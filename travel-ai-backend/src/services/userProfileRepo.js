import UserAccuracyProfile from "../models/UserAccuracyProfile.js";

export async function getOrBootstrap(userId) {
  let doc = await UserAccuracyProfile.findOne({ userId });
  if (!doc) {
    doc = await UserAccuracyProfile.create({ userId });
  }
  return doc;
}
