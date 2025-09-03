import 'package:athlete_x/pages/healthNotesPage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';

import 'pages/splash.dart';
import 'pages/onboarding.dart';
import 'pages/login.dart';
import 'pages/signup.dart';
import 'pages/profile.dart';
import 'pages/dashboard.dart';
import 'pages/health.dart';
import 'pages/workout_program.dart';
import 'pages/ai_workout.dart';
import 'pages/progress.dart';
import 'pages/challenges.dart';
import 'pages/community.dart';
import 'pages/settings.dart';
import 'pages/focus_mode.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('bn'),
        Locale('ta'),
        Locale('te'),
        Locale('gu'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const AthleteXApp(),
    ),
  );
}

class AuthModel extends ChangeNotifier {
  Map<String, dynamic>? user;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    if (email != null) {
      user = {'email': email, 'name': prefs.getString('user_name') ?? 'Athlete'};
      notifyListeners();
    }
  }

  Future<void> login(String email) async {
    user = {'email': email, 'name': email.split('@').first};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    await prefs.setString('user_name', user!['name']);
    notifyListeners();
  }

  Future<void> signup(Map<String, dynamic> payload) async {
    user = payload;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', payload['email'] ?? 'user@example.com');
    await prefs.setString('user_name', payload['name'] ?? 'Athlete');
    notifyListeners();
  }

  Future<void> logout() async {
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    notifyListeners();
  }

  bool get isAuthed => user != null;
}

class AppModel extends ChangeNotifier {
  int calories = 0;
  int minutes = 0;
  int perfectReps = 0;
  int streak = 0;

  String focusMode = 'Beginner';
  String program = 'Home';

  // Health
  double? bmi;
  double? bodyFat;
  int? rhr;
  int hydration = 0;
  double sleepHours = 0;
  int stress = 2;
  String injuryNote = '';
  int energyScore = 70;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    calories = prefs.getInt('calories') ?? 0;
    minutes = prefs.getInt('minutes') ?? 0;
    perfectReps = prefs.getInt('perfectReps') ?? 0;
    streak = prefs.getInt('streak') ?? 0;
    focusMode = prefs.getString('focusMode') ?? 'Beginner';
    program = prefs.getString('program') ?? 'Home';
    hydration = prefs.getInt('hydration') ?? 0;
    sleepHours = prefs.getDouble('sleepHours') ?? 0;
    stress = prefs.getInt('stress') ?? 2;
    injuryNote = prefs.getString('injuryNote') ?? '';
    energyScore = prefs.getInt('energyScore') ?? 70;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('calories', calories);
    await prefs.setInt('minutes', minutes);
    await prefs.setInt('perfectReps', perfectReps);
    await prefs.setInt('streak', streak);
    await prefs.setString('focusMode', focusMode);
    await prefs.setString('program', program);
    await prefs.setInt('hydration', hydration);
    await prefs.setDouble('sleepHours', sleepHours);
    await prefs.setInt('stress', stress);
    await prefs.setString('injuryNote', injuryNote);
    await prefs.setInt('energyScore', energyScore);
  }

  void addWorkout({int addCalories = 0, int addMinutes = 0, int addReps = 0}) {
    calories += addCalories;
    minutes += addMinutes;
    perfectReps += addReps;
    streak = (streak + 1).clamp(0, 999);
    save();
    notifyListeners();
  }
}

class AthleteXApp extends StatefulWidget {
  const AthleteXApp({super.key});

  @override
  State<AthleteXApp> createState() => _AthleteXAppState();
}

class _AthleteXAppState extends State<AthleteXApp> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final auth = AuthModel();
    final app = AppModel();
    await auth.load();
    await app.load();
    setState(() {
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const MaterialApp(
        home: Scaffold(
          backgroundColor: Color(0xFF0B0B0F),
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthModel()..load()),
        ChangeNotifierProvider(create: (_) => AppModel()..load()),
      ],
      child: MaterialApp(
        title: 'Athlete X',
        theme: ThemeData(
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xFFFF345B),
          scaffoldBackgroundColor: const Color(0xFF0B0B0F),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashPage(),
          '/onboarding': (context) => const OnboardingPage(),
          '/login': (context) => const LoginPage(),
          '/signup': (context) => const SignupPage(),
          '/profile': (context) => const ProfilePage(),
          '/dashboard': (context) => const DashboardPage(),
          '/health': (context) => const HealthPage(),
          '/program': (context) => const WorkoutProgramPage(),
          // Provide required arguments for AIWorkoutPage
          '/workout': (context) => const AIWorkoutPage(
                workoutId: 'defaultWorkout',
                exercise: 'Push-ups',
              ),
          '/progress': (context) => const ProgressPage(),
          '/challenges': (context) => const ChallengesPage(),
          '/community': (context) => const CommunityPage(),
          '/settings': (context) => const SettingsPage(),
          '/focus': (context) => const FocusModePage(),
          '/healthNotes': (context) => const HealthNotesPage(),
        },
      ),
    );
  }
}
