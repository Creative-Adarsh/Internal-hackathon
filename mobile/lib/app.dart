import 'package:flutter/material.dart';

import 'screens/onboarding.dart';
import 'theme/app_theme.dart';

class KumbhConnectApp extends StatelessWidget {
  const KumbhConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kumbh Connect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}

class MyApp extends KumbhConnectApp {
  const MyApp({super.key});
}
