import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'ui/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Knowledge Companion',
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
