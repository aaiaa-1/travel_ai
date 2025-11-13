// lib/features/search/widgets/search_results_list.dart

import 'package:flutter/material.dart';

import '../../../models/search_result.dart';
import 'search_result_card.dart';

typedef FeedbackCallback = Future<void> Function(
  SearchResult result,
  String action,
);

class SearchResultsList extends StatelessWidget {
  final List<SearchResult> results;
  final int topCount;
  final FeedbackCallback onSendFeedback;

  const SearchResultsList({
    super.key,
    required this.results,
    this.topCount = 3,
    required this.onSendFeedback,
  });

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return const Center(
        child: Text('No results yet. Try a search.'),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final r = results[index];
        final isTop = index < topCount;
        return SearchResultCard(
          result: r,
          showAiSection: isTop,
          onSendFeedback: onSendFeedback,
        );
      },
    );
  }
}
