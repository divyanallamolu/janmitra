import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/app.dart';
import 'package:janmitra_ai/src/services/firebase/firebase_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await FirebaseInitializer.initialize();

  runApp(const ProviderScope(child: JanMitraApp()));
}
