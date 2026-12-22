import 'package:flutter/material.dart';

import 'screens/auth/splash_screen.dart';
import 'services/api_config.dart';
import 'services/firebase_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseAuthService.initialize();
  runApp(const NexaApp());
}

class NexaApp extends StatelessWidget {
  const NexaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexa',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: ApiConfig.messengerKey,
      theme: ThemeData(
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF800E13)),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
