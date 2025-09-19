import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Your Knowledge Base"),
      ),
      body: const Center(
        child: Text(
          "No subjects yet.\nTap + to add your first subject!",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.mainGradient,
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.add, color: Colors.white),
          onPressed: () {
            // TODO: open Add Subject screen
          },
        ),
      ),
    );
  }
}
