// src/services/aiScorer.js
import { getOrBootstrap } from "./userProfileRepo.js";
import { callLlmForScore } from "./llmClient.js";

export async function evaluatePersonal({ searchQuery, productResult, userContext }) {
  const userId = userContext?.userId;
  if (!userId) throw new Error("userContext.userId is required");

  // 1) Get or create the user profile to read personalizedThreshold
  const profile = await getOrBootstrap(userId);

  // 2) Ask the open-source LLM for qualityScore + explanation
  const { qualityScore, explanation } = await callLlmForScore({
    searchQuery,
    productResult,
  });

  // 3) Return combined output in the expected shape
  return {
    qualityScore,
    explanation,
    personalizedThreshold: profile.personalizedThreshold,
  };
}
