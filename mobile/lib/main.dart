import 'package:flutter/material.dart';

import 'app.dart';
import 'screens/onboarding.dart';
import 'screens/sangam_splash.dart';

void main() {
  runApp(
    const KumbhConnectApp(home: SangamSplashScreen(nextScreen: SplashScreen())),
  );
}
