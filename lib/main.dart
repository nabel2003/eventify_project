import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pages/welcome_page.dart';
import 'pages/login_page.dart';
import 'pages/signup_page.dart';
import 'pages/main_screen.dart';
import 'pages/add_event_page.dart';



final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Eventify',
          
          //LIGHT THEME
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple, 
              brightness: Brightness.light
            ),
            scaffoldBackgroundColor: Colors.grey[50],
            textTheme: GoogleFonts.poppinsTextTheme(), 
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),

          //DARK PURPLE THEME
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F0518), 
            
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
              primary: Colors.deepPurpleAccent,
              surface: const Color(0xFF1D0C29),
            ),
            
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
            
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F0518),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            
            cardTheme: const CardThemeData(
              color: Color(0xFF1D0C29), 
              elevation: 4,
            ),
          ),

          //THEME MODE
          themeMode: mode,

          // Routes
          initialRoute: FirebaseAuth.instance.currentUser == null ? '/welcome' : '/home',
          routes: {
            '/welcome': (context) => const WelcomePage(),
            '/login': (context) => const LoginPage(),
            '/signup': (context) => const SignUpPage(),
            '/home': (context) => const MainScreen(),
            '/add_event': (context) => const AddEventPage(),
          },
        );
      },
    );
  }
}