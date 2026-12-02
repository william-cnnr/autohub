import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'screens/home/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // App Check untuk DEVELOPMENT / DEBUG
  //
  // Jangan gunakan Play Integrity dulu untuk debug build.
  // AndroidProvider.debug akan menghasilkan debug token
  // yang harus didaftarkan di Firebase Console.
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.debug,
  );

  // Initialize Firebase AI Logic
  FirebaseAI.googleAI();

  runApp(const AutoHubApp());
}

class AutoHubApp extends StatelessWidget {
  const AutoHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AutoHub',
      theme: AppTheme.lightTheme,
      home: const HomePage(),
    );
  }
}

