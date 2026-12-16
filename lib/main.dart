import 'package:flutter/material.dart';

import 'core/di/injection.dart';
import 'features/trip_planner/presentation/pages/trip_planner_page.dart';

void main() {
  configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TUI Trip Planner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TripPlannerPage(),
    );
  }
}
