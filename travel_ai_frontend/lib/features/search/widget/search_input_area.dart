// lib/features/search/widgets/search_input_area.dart

import 'package:flutter/material.dart';

class SearchInputArea extends StatelessWidget {
  final TextEditingController controller;
  final bool loading;
  final String? error;
  final VoidCallback onSearchPressed;

  const SearchInputArea({
    super.key,
    required this.controller,
    required this.loading,
    required this.error,
    required this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final background = colorScheme.surface; // light background
    final borderColor = colorScheme.outlineVariant.withOpacity(0.6);
    final iconColor = colorScheme.onSurface.withOpacity(0.7);
    final sendBg = colorScheme.primary;
    final sendIconColor = colorScheme.onPrimary;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                blurRadius: 12,
                offset: const Offset(0, 4),
                color: Colors.black.withOpacity(0.04),
              ),
            ],
          ),
          child: Row(
            children: [
              // "+" icon on the left
              IconButton(
                onPressed: () {
                  
                },
                icon: const Icon(Icons.add),
                color: iconColor,
                splashRadius: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),

              // Text field in the middle
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    hintText: 'Describe your trip…',
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Mic icon
              IconButton(
                onPressed: () {
                  
                },
                icon: const Icon(Icons.mic_none),
                color: iconColor,
                splashRadius: 20,
              ),

              const SizedBox(width: 4),

              // Round send button
              GestureDetector(
                onTap: loading ? null : onSearchPressed,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: loading ? sendBg.withOpacity(0.6) : sendBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.arrow_upward_rounded,
                            color: sendIconColor,
                            size: 18,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Error message below the bar
        if (error != null) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              error!,
              style: TextStyle(
                color: theme.colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
