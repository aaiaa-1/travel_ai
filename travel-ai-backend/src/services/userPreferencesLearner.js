import { getOrBootstrap } from "./userProfileRepo.js";

const ALPHA = 0.3;  // how fast stats react to new feedback
const GAMMA = 0.2;  // how fast threshold moves towards target

export async function updateUserProfile(userId, feedbackEvent) {
  const { shownScore, userAction } = feedbackEvent; // userAction: "flag_good" | "flag_bad"

  if (typeof shownScore !== "number") {
    throw new Error("shownScore must be a number");
  }
  if (!["flag_good", "flag_bad"].includes(userAction)) {
    throw new Error("userAction must be 'flag_good' or 'flag_bad'");
  }

  // 1) load or create profile
  const profile = await getOrBootstrap(userId);
  const stats = profile.stats || {};

  let meanScore = stats.meanScore ?? 80;
  let rejectRate = stats.rejectRate ?? 0.15;
  let totalSeen = stats.totalSeen ?? 0;
  let totalAccepted = stats.totalAccepted ?? 0;

  // 2) update counters
  totalSeen += 1;
  if (userAction === "flag_good") {
    totalAccepted += 1;
  }

  // 3) exponential moving averages for meanScore & rejectRate
  meanScore = ALPHA * shownScore + (1 - ALPHA) * meanScore;

  const isReject = userAction === "flag_bad" ? 1 : 0;
  rejectRate = ALPHA * isReject + (1 - ALPHA) * rejectRate;

  // 4) compute a "target" threshold based on stats
  let target = meanScore;

  // if they reject a lot, push target a bit ABOVE meanScore
  if (rejectRate > 0.5) {
    target += 5;
  }
  // if they rarely reject, allow slightly BELOW meanScore
  else if (rejectRate < 0.2) {
    target -= 5;
  }

  // clamp target
  if (target < 50) target = 50;
  if (target > 95) target = 95;

  // 5) slowly move personalizedThreshold towards target
  const current = profile.personalizedThreshold ?? 82;
  const updatedThreshold = (1 - GAMMA) * current + GAMMA * target;

  profile.personalizedThreshold = Math.round(updatedThreshold);
  profile.stats = {
    meanScore,
    rejectRate,
    totalSeen,
    totalAccepted,
  };
  profile.updatedAt = new Date();

  await profile.save();
  return profile;
}