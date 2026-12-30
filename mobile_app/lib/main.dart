import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/login_screen.dart';
import 'screens/volunteer_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  runApp(
    supabaseUrl.isEmpty || supabaseKey.isEmpty
        ? const _ConfigurationRequiredApp()
        : await _initializeApp(supabaseUrl, supabaseKey),
  );
}

Future<Widget> _initializeApp(String url, String key) async {
  try {
    await Supabase.initialize(url: url, publishableKey: key);
    return const JanSamvadApp();
  } catch (error) {
    return _StartupErrorApp(message: 'Supabase initialization failed: $error');
  }
}

class JanSamvadApp extends StatelessWidget {
  const JanSamvadApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'JAN-SAMVAD',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E3A5F),
            primary: const Color(0xFF1E3A5F),
          ),
          useMaterial3: true,
        ),
        home: const _AuthGate(),
      );
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          final session =
              snapshot.data?.session ?? Supabase.instance.client.auth.currentSession;
          if (session != null) return const VolunteerHomeScreen();
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return const LoginScreen();
        },
      );
}

class _ConfigurationRequiredApp extends StatelessWidget {
  const _ConfigurationRequiredApp();

  @override
  Widget build(BuildContext context) => const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Supabase configuration is missing. Run with '
                '--dart-define=SUPABASE_URL=... and '
                '--dart-define=SUPABASE_ANON_KEY=....',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
        ),
      );
}
