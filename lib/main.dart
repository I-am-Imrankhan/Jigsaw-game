import 'package:flutter/material.dart';
import 'screens/age_selection_screen.dart';

void main() {
  runApp(const KidsJigsawApp());
}

class KidsJigsawApp extends StatelessWidget {
  const KidsJigsawApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kids Jigsaw Puzzle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const AgeSelectionScreen(),
    );
  }
}
