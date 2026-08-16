import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'firebase_options.dart';
import 'screens/playlist_generator_page.dart';
import 'screens/home_page.dart';
import 'screens/login_page.dart';
import 'screens/music_survey_page.dart';
import 'screens/preferences_onboarding_page.dart';
import 'screens/profile_page.dart';
import 'screens/signup_page.dart';
import 'screens/welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: 'assets/.env');
  } catch (_) {
    // `assets/.env` is optional if OPENAI_API_KEY is passed via --dart-define.
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on UnsupportedError {
    // Firebase not configured for this platform (e.g. Windows).
  } catch (_) {
    // If Firebase init fails, keep app runnable; auth will show error.
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GlucoSync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E6E9E)),
        useMaterial3: true,
      ),
      routes: {
        LoginPage.routeName: (_) => const LoginPage(),
        SignupPage.routeName: (_) => const SignupPage(),
        PreferencesOnboardingPage.routeName: (_) =>
            const PreferencesOnboardingPage(),
        WelcomePage.routeName: (_) => const WelcomePage(),
        HomePage.routeName: (_) => const HomePage(),
        MusicSurveyPage.routeName: (_) => const MusicSurveyPage(),
        ProfilePage.routeName: (_) => const ProfilePage(),
        PlaylistGeneratorPage.routeName: (_) => const PlaylistGeneratorPage(),
        PlaylistGeneratorPage.legacyRouteName: (_) =>
            const PlaylistGeneratorPage(),
      },
      initialRoute: LoginPage.routeName,
    );
  }
}
