// test_personalized_accuracy.js
// Run with: node test_personalized_accuracy.js
// (or integrate with your test runner)

const assert = require('node:assert/strict');

const BASE_URL = process.env.BASE_URL || 'http://localhost:3000/api/v1';

async function postJson(path, body) {
  const res = await fetch(`${BASE_URL}${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });

  const text = await res.text();
  let json;
  try {
    json = JSON.parse(text);
  } catch (e) {
    throw new Error(`Non-JSON response (${res.status}): ${text}`);
  }

  if (!res.ok) {
    throw new Error(`HTTP ${res.status}: ${text}`);
  }

  return json;
}

async function run() {
  const searchQuery =
    "Aya Hamza wants to travel to Spain and she wants to visit historical places and experience a flamenco show but doesn't like to walk a lot";

  const userContext = { userId: 'u_234' };

  const s1 = {
    id: 's1',
    country: 'spain',
    city: 'barcelona',
    type: 'hotel',
    title: 'Hotel Ramblas Barcelona',
    snippet:
      'Budget hotel near La Rambla and the Gothic Quarter · €130/night',
    url: 'https://ex.com/hotel-ramblas',
  };

  const s2 = {
    id: 's2',
    country: 'spain',
    city: 'madrid',
    type: 'activity',
    title: 'Madrid City Walking Tour',
    snippet:
      '2-hour guided tour through Puerta del Sol and Plaza Mayor · €25/person',
    url: 'https://ex.com/madrid-walk',
  };

  const s3 = {
    id: 's3',
    country: 'spain',
    city: 'sevilla',
    type: 'activity',
    title: 'Flamenco Show in Seville',
    snippet:
      'Authentic nightly flamenco performance · €40 · cultural experience',
    url: 'https://ex.com/flamenco-seville',
  };

  console.log('→ Testing /accuracy/evaluate-personal …');

  const [r1, r2, r3] = await Promise.all([
    postJson('/accuracy/evaluate-personal', {
      searchQuery,
      productResult: s1,
      userContext,
    }),
    postJson('/accuracy/evaluate-personal', {
      searchQuery,
      productResult: s2,
      userContext,
    }),
    postJson('/accuracy/evaluate-personal', {
      searchQuery,
      productResult: s3,
      userContext,
    }),
  ]);

  function checkShape(label, res) {
    assert.equal(typeof res.qualityScore, 'number', `${label}: qualityScore`);
    assert.ok(
      res.qualityScore >= 0 && res.qualityScore <= 100,
      `${label}: qualityScore range`,
    );
    assert.equal(typeof res.explanation, 'string', `${label}: explanation`);
  }

  checkShape('s1', r1);
  checkShape('s2', r2);
  checkShape('s3', r3);

  console.log('  ✓ response shape ok');

  // Expect hotel + flamenco to be strong matches,
  // and walking tour to be noticeably worse.
  console.log('  scores:', {
    hotel: r1.qualityScore,
    walk: r2.qualityScore,
    flamenco: r3.qualityScore,
  });

  assert.ok(
    r1.qualityScore >= 80,
    `hotel should be high (>=80), got ${r1.qualityScore}`,
  );
  assert.ok(
    r3.qualityScore >= 80,
    `flamenco should be high (>=80), got ${r3.qualityScore}`,
  );
  assert.ok(
    r2.qualityScore <= r1.qualityScore - 10 &&
      r2.qualityScore <= r3.qualityScore - 10,
    `walking tour should be clearly worse than hotel/flamenco`,
  );

  console.log('  ✓ personalized accuracy behaviour looks good ✅');
}

run().catch((err) => {
  console.error('TEST FAILED ❌');
  console.error(err);
  process.exit(1);
});
