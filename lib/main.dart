import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/wrapper.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Supabase
  await Supabase.initialize(
    url: "https://jinzfsalobbkdjkjjaal.supabase.co", // 🔑 Replace with your Supabase Project URL
    anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imppbnpmc2Fsb2Jia2Rqa2pqYWFsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkzMjI3ODEsImV4cCI6MjA3NDg5ODc4MX0.YXhn7yy89ax0LQ3FHEJkjApbCmFsdwH_aDaT1J3pEfQ",                    // 🔑 Replace with your Supabase anon/public key
  );

  runApp(const AiKnowledgeApp());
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
