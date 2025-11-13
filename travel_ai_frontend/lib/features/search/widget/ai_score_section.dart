import 'package:flutter/material.dart';
import '../../../models/search_result.dart';
import 'search_results_list.dart';

class AiScoreSection extends StatelessWidget {
  final SearchResult result;
  final FeedbackCallback onSendFeedback;

  const AiScoreSection({
    super.key,
    required this.result,
    required this.onSendFeedback,
  });

  Color _scoreColor(int score) {
    if (score >= 90) return const Color(0xFFA7C957);
    if (score >= 70) return const Color(0xFFF1C40F);
    return const Color(0xFFBC4749);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final score = result.aiScore;

    if (result.isScoring) {
      return Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 8),
          Text(
            "AI is evaluating...",
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      );
    }

    if (result.scoringFailed) {
      return Text(
        'AI evaluation unavailable',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    if (score == null) {
      return const SizedBox.shrink();
    }

    final color = _scoreColor(score);
    final explanation = result.aiExplanation ?? 'No explanation available';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side: score pill + view details + threshold (threshold is top-aligned)
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Score pill and details stacked
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.12),
                          color.withOpacity(0.22),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 16, color: color),
                        const SizedBox(width: 6),
                        Text(
                          "AI Score: $score",
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: color,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // View details button
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('AI Explanation'),
                          content: Text(explanation),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceVariant.withOpacity(
                          0.5,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "View Details",
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(
                                0.8,
                              ),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 12),

              // Personalized threshold aligned to the top of the score pill
              if (result.personalizedThreshold != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Your bar: ${result.personalizedThreshold}",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Right side: feedback buttons, top-aligned
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                _feedbackButton(
                  context,
                  icon: Icons.thumb_up_rounded,
                  action: () => onSendFeedback(result, 'flag_good'),
                  bgColor: const Color(0xFFA7C957), // green background
                  iconColor: const Color.fromARGB(255, 89, 105, 50),
                ),
                const SizedBox(width: 10),
                _feedbackButton(
                  context,
                  icon: Icons.thumb_down_rounded,
                  action: () => onSendFeedback(result, 'flag_bad'),
                  bgColor: const Color(0xFFFFC4C4), // light red/pink background
                  iconColor: const Color(0xFFBC4749), // red icon
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _feedbackButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback action,
    required Color bgColor,
    required Color iconColor,
  }) {
    return InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(shape: BoxShape.circle, color: bgColor),
        child: Icon(icon, size: 18, color: iconColor),
      ),
    );
  }
}
