class SearchResult {
  final String id;
  final String type;
  final String title;
  final String snippet;
  final String url;

  int? aiScore;
  String? aiExplanation;
  int? personalizedThreshold;
  bool isScoring;
  bool scoringFailed;

  SearchResult({
    required this.id,
    required this.type,
    required this.title,
    required this.snippet,
    required this.url,
    this.aiScore,
    this.aiExplanation,
    this.personalizedThreshold,
    this.isScoring = false,
    this.scoringFailed = false,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      snippet: json['snippet'] ?? '',
      url: json['url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'snippet': snippet,
      'url': url,
    };
  }
}
