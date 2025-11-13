// src/services/llmClient.js
const LLM_HOST = process.env.LLM_HOST || "http://localhost:11434";
const LLM_MODEL = process.env.LLM_MODEL || "llama3.1";

function buildPrompt({ searchQuery, productResult }) {
  return `
You are a PRAGMATIC travel relevance evaluator, not overly strict.

You are given:
- A user search query describing their travel intent.
- A single candidate result with metadata.

First, infer the user's core intent from the query:
- Destination (country, and city if clearly specified).
- Type of trip and experiences they want (e.g. flamenco show, historical places, hotel/lodging, museums, walking tours).
- Any strong dislikes or constraints (e.g. "doesn't like to walk a lot").
- Budget direction (is the budget tight, normal, or clearly very high for the mentioned items).

User query:
"${searchQuery}"

Result:
- Title: "${productResult.title || ""}"
- Snippet: "${productResult.snippet || ""}"
- Country: "${productResult.country || ""}"
- City: "${productResult.city || ""}"
- Type: "${productResult.type || ""}"
- URL: "${productResult.url || ""}"

Evaluate how good this result is for the query, considering:

1) Destination match (be FLEXIBLE)
   - Country match is a strong positive. If the result is in the correct country, do NOT heavily penalize city differences unless the query clearly insists on a specific city and the result is obviously wrong.
   - If the query just says "Spain", then Barcelona, Madrid, Seville, etc. should all be treated as good matches on destination.

2) Experience / intent match (most important)
   - Check if the result's type, title, or snippet matches the experiences the user wants.
   - Examples:
     - If the user wants a flamenco show, any flamenco show in Spain is a STRONG positive match, even if the city is different.
     - If the user says they don't like walking, then "walking tour", "walking tour", or similar should be penalized.
     - If the user wants to travel to a country, hotels in that country are usually GOOD matches, even if the query didn't explicitly say "hotel".
   - If the experience is explicitly mentioned in the title or snippet (e.g. "Flamenco Show", "Hotel", "Walking Tour"), treat that as strong evidence and DO NOT claim that experience is missing.

3) Budget alignment (only penalize when clearly necessary)
   - Treat the user's budget as an UPPER limit, not something to use against cheap results.
   - If the budget is very high relative to the price (for example, a €40 activity with a $10k trip budget), then do NOT penalize on budget at all.
   - Only penalize budget when:
     - The result is obviously too expensive for the stated budget, OR
     - The description clearly conflicts with the user's budget constraints.
   - If there's no clear conflict, assume the budget is fine and do not lower the score for it.

4) Overall usefulness
   - Ask: "If I were planning this trip, would this be a helpful, reasonable result to click?"
   - Prefer being slightly generous for results that are clearly in the right country and align with core experiences.

Scoring guidelines (to guide you, not to be returned):
- 90–100: Very strong match on destination and core intent/experience (e.g. hotel in the right country, perfect activity like flamenco that matches what they want). No obvious budget or preference conflict.
- 70–89: Good match with minor gaps (e.g. right country + right general type, but misses a secondary preference).
- 40–69: Partial match (e.g. right country but activity conflicts with a key dislike, such as a walking tour for someone who hates walking).
- 0–39: Poor or mostly irrelevant match.

Important rules:
- Do NOT invent details that are not present in the query or result.
- Do NOT exaggerate city mismatches if the query is about a country-level trip.
- Do NOT penalize cheap or reasonably priced results when the user's budget is clearly high.
- Keep your reasoning consistent with the data.

Return STRICT JSON ONLY with this exact shape:
{
  "qualityScore": <integer between 0 and 100>,
  "explanation": "<1–2 short sentences explaining key matches and mismatches>"
}

No extra text, no markdown, no comments, no backticks.
  `.trim();
}

function extractJson(text) {
  // Try to find the first {...} block and parse it
  const match = text.match(/\{[\s\S]*\}/);
  if (!match) throw new Error("No JSON found in LLM output");
  return JSON.parse(match[0]);
}

export async function callLlmForScore({ searchQuery, productResult }) {
  const prompt = buildPrompt({ searchQuery, productResult });

  const res = await fetch(`${LLM_HOST}/api/chat`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      model: LLM_MODEL,
      stream: false,
      messages: [
        {
          role: "system",
          content: "You are a strict JSON-only travel result evaluator.",
        },
        { role: "user", content: prompt },
      ],
    }),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`LLM error: ${res.status} ${text}`);
  }

  const data = await res.json();
  const content = data.message?.content || "";
  let parsed = extractJson(content);

  // Normalize & clamp
  let score = Number(parsed.qualityScore);
  if (Number.isNaN(score)) score = 50;
  score = Math.max(0, Math.min(100, Math.round(score)));

  const explanation =
    String(parsed.explanation || "").trim() || "No explanation provided.";

  return { qualityScore: score, explanation };
}
