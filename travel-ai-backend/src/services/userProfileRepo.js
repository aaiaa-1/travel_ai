import UserAccuracyProfile from "../models/UserAccuracyProfile.js";

export async function getOrBootstrap(userId) {
  const doc = await UserAccuracyProfile.findOneAndUpdate(
    { userId },
    { $setOnInsert: { userId } },
    {
      upsert: true, // create if not exists
      new: true,    // return the new/updated document
    }
  );

  return doc;
}
