import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/diagnosis_provider.dart';
import 'providers/history_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final diagnosisProvider = DiagnosisProvider();
  await diagnosisProvider.initClassifier();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppAuthProvider()),
        ChangeNotifierProvider.value(value: diagnosisProvider),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: const PlantGuardApp(),
    ),
  );
}