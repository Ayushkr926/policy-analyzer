import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'HOme/provider/economic_provider.dart';
import 'HOme/provider/userprovider.dart';
import 'HOme/provider/news_provider.dart';
import 'HOme/screen/main_screen/main_navigation_screen.dart';
import 'Auth/screen/main_screen/auth_main_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase already initialized');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<UserProvider>(
          create: (_) {
            final provider = UserProvider();
            provider.init(); // Listen to auth state
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => EconomicProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => NewsProvider()..fetchNews(),
        ),
      ],
      child: MaterialApp(
        title: 'Policy Intelligence',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.deepOrange,
          scaffoldBackgroundColor: const Color(0xFFF0F2F6),
          fontFamily: 'Roboto',
          useMaterial3: true,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

// ─── AUTH GATE ─────────────────────────────────────────────────────────────
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // ⏳ Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0D0F14),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFFF6B1A)),
            ),
          );
        }

        // ✅ Logged in → Home
        if (snapshot.hasData && snapshot.data != null) {
          return const MainNavigationScreen();
        }

        // ❌ Not logged in → Auth
        return const Authscreen();
      },
    );
  }
}