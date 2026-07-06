import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'pages/home_page.dart';
import 'providers/todo_provider.dart';
import 'data/todo_model.dart';
import 'util/onboarding_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. TIMEZONE (FOR NOTIFICATIONS)
  tz.initializeTimeZones();
  
  // 2. HIVE
  await Hive.initFlutter();
  Hive.registerAdapter(TodoAdapter());
  
  // 3. ONBOARDING CHECK
  final showOnboarding = await OnboardingScreen.shouldShow();

  runApp(MyApp(showOnboarding: showOnboarding));
}

class MyApp extends StatelessWidget {
  final bool showOnboarding;
  const MyApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TodoProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TodoApp',
        theme: ThemeData(
          useMaterial3: false,
          primarySwatch: Colors.yellow,
          scaffoldBackgroundColor: Colors.yellow[200],
          textTheme: GoogleFonts.pixelifySansTextTheme(
            Theme.of(context).textTheme.apply(fontSizeFactor: 1.1, fontSizeDelta: 1),
          ),
          chipTheme: ChipThemeData(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            labelStyle: GoogleFonts.pixelifySans(),
          ),
        ),
        home: showOnboarding ? const OnboardingScreen() : const HomePage(),
      ),
    );
  }
}
