import { getOrBootstrap } from "../services/userProfileRepo.js";
import { evaluatePersonal } from "../services/aiScorer.js";
import { updateUserProfile } from "../services/userPreferencesLearner.js";

export async function getProfile(req, res) {
  const { userId } = req.params;
  try {
    const profile = await getOrBootstrap(userId);
    res.json({
      userId: profile.userId,
      personalizedThreshold: profile.personalizedThreshold,
      stats: profile.stats,
      updatedAt: profile.updatedAt
    });
  } catch (e) {
    res.status(500).json({ error: "Failed to fetch profile" });
  }
}

export async function evaluatePersonalController(req, res) {
  try {
    const { searchQuery, productResult, userContext } = req.body;

    if (!searchQuery || !productResult || !userContext?.userId) {
      return res
        .status(400)
        .json({ error: "searchQuery, productResult, and userContext.userId are required" });
    }

    const result = await evaluatePersonal({ searchQuery, productResult, userContext });

    res.json(result); // { qualityScore, explanation, personalizedThreshold }
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Failed to evaluate personal accuracy" });
  }
}

export async function recordFeedback(req, res) {
  try {
    const { userId, resultId, shownScore, userAction } = req.body;

    if (!userId || typeof shownScore !== "number" || !userAction) {
      return res.status(400).json({
        error: "userId, shownScore (number), and userAction are required",
      });
    }

    const updatedProfile = await updateUserProfile(userId, {
      resultId,
      shownScore,
      userAction,
    });

    res.json({
      userId: updatedProfile.userId,
      personalizedThreshold: updatedProfile.personalizedThreshold,
      stats: updatedProfile.stats,
      updatedAt: updatedProfile.updatedAt,
    });
  } catch (err) {
    console.error("Error recording feedback:", err);
    res.status(500).json({ error: "Failed to record feedback" });
  }
}
