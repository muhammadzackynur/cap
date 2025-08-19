// lib/main.dart

import 'package:flutter/material.dart';
import 'package:rab_chart_app/screens/chart_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RAB Chart',
      debugShowCheckedModeBanner: false, // Menghilangkan banner debug
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      home: ChartScreen(),
    );
  }
}
