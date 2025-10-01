import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'auth/wrapper.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'models/profile_manager.dart';
import 'models/qa_chat_message.dart';
import 'models/subject_resource_model.dart';
import 'models/summary_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(SummaryAdapter());
  Hive.registerAdapter(SubjectResourceAdapter());
  Hive.registerAdapter(QAChatMessageAdapter());

  // Open Hive boxes safely
  await _openHiveBox<Summary>('summaries');
  await _openHiveBox<SubjectResource>('resources');
  await _openHiveBox<QAChatMessage>('qa_chat_messages');

  // Initialize profile manager
  await ProfileManager.init();

  runApp(const AiKnowledgeApp());
}

// Reusable safe box opener
Future<void> _openHiveBox<T>(String boxName) async {
  try {
    await Hive.openBox<T>(boxName);
  } catch (e) {
    debugPrint("Error opening $boxName box: $e");
    await Hive.deleteBoxFromDisk(boxName); // delete corrupt box
    await Hive.openBox<T>(boxName); // reopen clean
  }
}

class AiKnowledgeApp extends StatelessWidget {
  const AiKnowledgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Wrapper(),
    );
  }
}
