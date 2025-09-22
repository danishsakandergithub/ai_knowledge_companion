import 'package:ai_knowledge_companion/ui/screens/subject_resource_model.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'auth/wrapper.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapter for Resource/Subject model
  Hive.registerAdapter(SubjectResourceAdapter());

  // Open user profile box (local storage for profile pic and name)
  await Hive.openBox('userProfileBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home:  Wrapper(), // Wrapper decides login or home
    );
  }
}
