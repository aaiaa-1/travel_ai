// lib/services/travel_api_service.dart

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../models/search_result.dart';

class PersonalScore {
  final int? qualityScore;
  final String? explanation;
  final int? personalizedThreshold;

  PersonalScore({
    this.qualityScore,
    this.explanation,
    this.personalizedThreshold,
  });
}

class TravelApiService {
  final http.Client _client;

  TravelApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<SearchResult>> search({
    required String query,
    required String userId,
  }) async {
    final res = await _client.post(
      Uri.parse('$backendBaseUrl/search'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'query': query,
        'userId': userId,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception('Search failed: ${res.statusCode}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final List list = data['results'] as List;

    return list
        .map((e) => SearchResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PersonalScore> evaluatePersonal({
    required String searchQuery,
    required String userId,
    required SearchResult result,
  }) async {
    final res = await _client.post(
      Uri.parse('$backendBaseUrl/accuracy/evaluate-personal'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'searchQuery': searchQuery,
        'productResult': result.toJson(),
        'userContext': {'userId': userId},
      }),
    );

    if (res.statusCode != 200) {
      throw Exception('Scoring failed: ${res.statusCode}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return PersonalScore(
      qualityScore: data['qualityScore'] as int?,
      explanation: data['explanation'] as String?,
      personalizedThreshold: data['personalizedThreshold'] as int?,
    );
  }

  Future<void> sendFeedback({
    required String userId,
    required SearchResult result,
    required int shownScore,
    required String action, // "flag_good" or "flag_bad"
  }) async {
    await _client.post(
      Uri.parse('$backendBaseUrl/accuracy/feedback'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'resultId': result.id,
        'shownScore': shownScore,
        'userAction': action,
      }),
    );
  }

  void dispose() {
    _client.close();
  }
}
