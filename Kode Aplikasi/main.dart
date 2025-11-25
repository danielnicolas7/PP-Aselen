import 'package:Aselen/tools/notif.dart';
import 'package:flutter/material.dart';
import 'screen/screen_home.dart';
import 'screen/screen_login.dart';
import 'screen/screen_register.dart';
import 'screen/screen_splash.dart';
import 'screen/screen_setting.dart';
import 'screen/screen_chat.dart';
import 'screen/screen_about.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// https://aselen-c47a6-default-rtdb.firebaseio.com/

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      initialRoute: SplashScreen.id,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case SplashScreen.id:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case RegisterScreen.id:
            return MaterialPageRoute(builder: (_) => const RegisterScreen());
          case LoginScreen.id:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case HomeScreen.id:
            return MaterialPageRoute(builder: (_) => const HomeScreen());
          case SettingScreen.id:
            return MaterialPageRoute(builder: (_) => const SettingScreen());
          case AboutScreen.id:
            return MaterialPageRoute(builder: (_) => const AboutScreen());
          case ChatScreen.id:
            // Handle arguments for ChatScreen
            final args = settings.arguments as Map<String, String>?;
            if (args != null) {
              return MaterialPageRoute(
                builder:
                    (_) => ChatScreen(
                      username: args['username'] ?? 'User',
                      bpm: args['bpm'] ?? '--',
                      temperature: args['temperature'] ?? '--',
                      breath: args['breath'] ?? '--',
                      co2: args['co2'] ?? '--',
                      condition: args['condition'] ?? '--',
                    ),
              );
            }
            // Fallback if no arguments are provided
            return MaterialPageRoute(
              builder:
                  (_) => const ChatScreen(
                    username: 'User',
                    bpm: '--',
                    temperature: '--',
                    breath: '--',
                    co2: '--',
                    condition: '--',
                  ),
            );
          default:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
        }
      },
    );
  }
}
