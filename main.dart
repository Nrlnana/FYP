import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme/app_theme.dart';
import 'models/game_state.dart';
import 'screens/splash_screen.dart';
import 'screens/setup_name_screen.dart';
import 'screens/home_screen.dart';
import 'screens/image_match_screen.dart';
import 'screens/audio_quiz_screen.dart';
import 'screens/spelling_screen.dart';
import 'screens/feedback_screen.dart';
import 'screens/result_screen.dart';
import 'screens/badges_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/kp_game_screen.dart';
import 'screens/kp_result_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(
    ChangeNotifierProvider(
      create: (_) => GameState(),
      child: const LearnSmartApp(),
    ),
  );
}

class LearnSmartApp extends StatelessWidget {
  const LearnSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base   = AppTheme.theme;
    final themed = base.copyWith(
      textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(
        bodyColor: AppColors.white,
        displayColor: AppColors.white,
      ),
    );
    return MaterialApp(
      title: 'LearnSmart',
      debugShowCheckedModeBanner: false,
      theme: themed,
      initialRoute: '/splash',
      routes: {
        '/splash':      (_) => const SplashScreen(),
        '/setup-name':  (_) => const SetupNameScreen(),   // ← skrin nama (kali pertama)
        '/home':        (_) => const HomeScreen(),
        '/image-match': (_) => const ImageMatchScreen(),
        '/audio-quiz':  (_) => const AudioQuizScreen(),
        '/spelling':    (_) => const SpellingScreen(),
        '/feedback':    (_) => const FeedbackScreen(),
        '/result':      (_) => const ResultScreen(),
        '/badges':      (_) => const BadgesScreen(),
        '/profile':     (_) => const ProfileScreen(),
        '/kp-game':     (_) => const KpGameScreen(),
        '/kp-result':   (_) => const KpResultScreen(),
      },
    );
  }
}
