// lib/features/search/search_page.dart

import 'package:flutter/material.dart';
import 'package:travel_ai_frontend/features/search/widget/search_input_area.dart';
import 'package:travel_ai_frontend/features/search/widget/search_results_list.dart';
import '../../core/app_header.dart';

import '../../models/search_result.dart';
import '../../services/travel_api_service.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _queryController = TextEditingController(
    text:
        'Aya Hamza wants to travel to Spain with a budget of 10k\$ for 10 days',
  );

  final String _userId = 'u_123';
  late final TravelApiService _apiService;

  bool _loadingSearch = false;
  String? _error;
  List<SearchResult> _results = [];

  @override
  void initState() {
    super.initState();
    _apiService = TravelApiService();
  }

  @override
  void dispose() {
    _queryController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    setState(() {
      _loadingSearch = true;
      _error = null;
      _results = [];
    });

    try {
      final results = await _apiService.search(
        query: _queryController.text,
        userId: _userId,
      );

      setState(() {
        _results = results;
      });

      await _scoreTopThree();
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _loadingSearch = false;
      });
    }
  }

  Future<void> _scoreTopThree() async {
    final top3 = _results.take(3).toList();

    for (final r in top3) {
      if (!mounted) return;
      setState(() {
        r.isScoring = true;
        r.scoringFailed = false;
      });

      try {
        final score = await _apiService.evaluatePersonal(
          searchQuery: _queryController.text,
          userId: _userId,
          result: r,
        );

        if (!mounted) return;

        setState(() {
          r.aiScore = score.qualityScore;
          r.aiExplanation = score.explanation;
          r.personalizedThreshold = score.personalizedThreshold;
          r.isScoring = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          r.isScoring = false;
          r.scoringFailed = true;
        });
      }
    }
  }

  Future<void> _sendFeedback(SearchResult r, String action) async {
    if (r.aiScore == null) return;

    await _apiService.sendFeedback(
      userId: _userId,
      result: r,
      shownScore: r.aiScore!,
      action: action,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          action == 'flag_good'
              ? 'Thanks for the positive feedback!'
              : 'Thanks, we\'ll learn from that.',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use a custom, modern header
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(110),
        child: const AppHeader(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 80),

            SearchInputArea(
              controller: _queryController,
              loading: _loadingSearch,
              error: _error,
              onSearchPressed: _runSearch,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SearchResultsList(
                results: _results,
                topCount: 3,
                onSendFeedback: _sendFeedback,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
