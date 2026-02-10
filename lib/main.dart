import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

/// Main entry point for the Plant Disease Detection app
void main() {
  runApp(const PlantDiseaseApp());
}

/// Root application widget
class PlantDiseaseApp extends StatelessWidget {
  const PlantDiseaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plant Disease Detection',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      // Single page application - HomeScreen is the only screen
      home: const HomeScreen(),
    );
  }
}
