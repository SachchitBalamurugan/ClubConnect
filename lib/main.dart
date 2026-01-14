import 'package:bpa_2026_event_app/home_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

FirebaseMessaging messaging = FirebaseMessaging.instance;

void getToken() async {
  String? token = await messaging.getToken();
  print("FCM Token: $token");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  getToken();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  static const Color primaryRed = Color(0xFFF15156);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClubConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
        primaryColor: primaryRed,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(
            color: primaryRed,
          ),
        ),
        iconTheme: const IconThemeData(
          color: primaryRed,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: primaryRed,
          selectionColor: Color(0x33F15156),
          selectionHandleColor: primaryRed,
        ),
        colorScheme: ColorScheme.light(
          primary: primaryRed,
          onPrimary: Colors.white,
          surface: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
