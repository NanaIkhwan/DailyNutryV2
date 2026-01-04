import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

// Pages
import 'pages/beranda_page.dart';
import 'pages/chatbotpage.dart';
import 'upload_page.dart';

// Auth & Splash
import 'views/splash/splash_screen.dart';
import 'views/auth/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color primaryGreen = Color.fromARGB(255, 20, 216, 79);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daily Nutri App',

      // =======================
      // 🌞 LIGHT THEME
      // =======================
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,

        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
        ),

        scaffoldBackgroundColor: Colors.white,

        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),

      // =======================
      // 🌙 DARK THEME
      // =======================
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,

        colorScheme: const ColorScheme.dark(
          primary: primaryGreen,       // HIJAU TIDAK DIGELAPKAN
          onPrimary: Colors.white,
          surface: Color(0xFF121212),
          onSurface: Colors.white,
        ),

        scaffoldBackgroundColor: Color(0xFF121212),

        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),

      // =======================
      // 📱 FOLLOW SYSTEM
      // =======================
      themeMode: ThemeMode.system,

      // =======================
      // 🚀 INITIAL PAGE
      // =======================
      home: const SplashScreenWidget(),

      // =======================
      // 🧭 ROUTES
      // =======================
      routes: {
        '/login': (context) => const Login(),
        '/home': (context) => const BerandaPage(),
        '/beranda': (context) => const BerandaPage(),
        '/upload': (context) => const UploadPage(),
        '/chatbot': (context) => const ChatbotPage(),
      },
    );
  }
}