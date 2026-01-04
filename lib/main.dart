
import 'package:flutter/material.dart';
import 'package:flutter_notes_app_week7/config/supabase_config.dart';
import 'package:flutter_notes_app_week7/domains/notes/auth/auth_provider.dart';
import 'package:flutter_notes_app_week7/screens/login_screen.dart';
import 'package:flutter_notes_app_week7/screens/notes_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Entry point of the Notes App.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const ProviderScope(child: NotesApp()));
}

/// Root widget of the Notes App.
class NotesApp extends StatelessWidget {
  /// Creates the root [NotesApp] widget.
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const AuthGate(),
    );
  }
}

/// Widget that handles authentication state and redirects accordingly.
class AuthGate extends ConsumerWidget {
  /// Creates an [AuthGate] widget.
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: Center(child: Text('Error: $error')),
      ),
      data: (state) {
        if (state.session != null) {
          return const NotesScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
