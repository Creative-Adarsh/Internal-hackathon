import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'screens/onboarding.dart';
import 'screens/sangam_splash.dart';
import 'services/auth_service.dart';
import 'services/report_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ReportService()),
      ],
      child: const KumbhConnectApp(home: SangamSplashScreen(nextScreen: SplashScreen())),
    ),
  );
}
