const MOCK_DATA = [
  // ------- SPAIN -------
  {
    id: "s1",
    country: "spain",
    city: "barcelona",
    type: "hotel",
    title: "Hotel Ramblas Barcelona",
    snippet: "Budget hotel near La Rambla and the Gothic Quarter · €130/night",
    url: "https://ex.com/hotel-ramblas",
  },

  {
    id: "s2",
    country: "spain",
    city: "madrid",
    type: "activity",
    title: "Madrid City Walking Tour",
    snippet:
      "2-hour guided tour through Puerta del Sol and Plaza Mayor · €25/person",
    url: "https://ex.com/madrid-walk",
  },

  {
    id: "s3",
    country: "spain",
    city: "sevilla",
    type: "activity",
    title: "Flamenco Show in Seville",
    snippet:
      "Authentic nightly flamenco performance · €40 · cultural experience",
    url: "https://ex.com/flamenco-seville",
  },

  {
    id: "s4",
    country: "spain",
    city: "valencia",
    type: "restaurant",
    title: "La Paella de Oro",
    snippet: "Seafood paella specialist on Valencia’s beach front · €€",
    url: "https://ex.com/paella-valencia",
  },

  // ------- JAPAN -------
  {
    id: "j1",
    country: "japan",
    city: "tokyo",
    type: "hotel",
    title: "Shinjuku Business Hotel",
    snippet: "Modern hotel close to Shinjuku station · ¥12,000/night",
    url: "https://ex.com/tokyo-hotel",
  },

  {
    id: "j2",
    country: "japan",
    city: "kyoto",
    type: "activity",
    title: "Arashiyama Bamboo Grove Hike",
    snippet: "Scenic forest trail near Kyoto temples · free entry",
    url: "https://ex.com/arashiyama-hike",
  },

  {
    id: "j3",
    country: "japan",
    city: "kyoto",
    type: "restaurant",
    title: "Shojin-Ryori Zen Cuisine",
    snippet: "Vegetarian Buddhist temple meal · ¥4,500 set menu",
    url: "https://ex.com/shojin-ryori",
  },

  // ------- FRANCE -------
  {
    id: "f1",
    country: "france",
    city: "paris",
    type: "hotel",
    title: "Hotel du Louvre Paris",
    snippet: "Luxury 5-star stay near the Louvre Museum · €400/night",
    url: "https://ex.com/louvre-paris",
  },

  {
    id: "f2",
    country: "france",
    city: "nice",
    type: "activity",
    title: "French Riviera Boat Tour",
    snippet: "Half-day sailing experience from Nice harbor · €80",
    url: "https://ex.com/nice-boat",
  },

  // ------- ITALY -------
  {
    id: "i1",
    country: "italy",
    city: "rome",
    type: "activity",
    title: "Colosseum Guided Tour",
    snippet: "Explore ancient Rome · skip-the-line tickets · €60",
    url: "https://ex.com/colosseum-tour",
  },

  {
    id: "i2",
    country: "italy",
    city: "florence",
    type: "restaurant",
    title: "Trattoria Toscana",
    snippet: "Authentic Italian cuisine · €€ · family-run restaurant",
    url: "https://ex.com/trattoria-florence",
  },
];

function matches(q, item) {
  if (!q) return true;
  const t = q.toLowerCase();
  return (
    item.title.toLowerCase().includes(t) ||
    item.snippet.toLowerCase().includes(t) ||
    (item.city && t.includes(item.city)) ||
    (item.country && t.includes(item.country))
  );
}

export async function search(req, res) {
  const { query, userId } = req.body;
  if (!query) return res.status(400).json({ error: "query is required" });

  let results = MOCK_DATA.filter((item) => matches(query, item));

  if (results.length === 0) results = DATA.slice(0, 3);
  
  results = results.slice(0, 3);

  res.json({ query, userId, results });
}
