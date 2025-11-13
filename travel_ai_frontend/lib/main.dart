// lib/main.dart

import 'package:flutter/material.dart';

import 'features/search/search_page.dart';

void main() {
  runApp(const TravelAiApp());
}

class TravelAiApp extends StatelessWidget {
  const TravelAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel AI Scorer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const SearchPage(),
    );
  }
}