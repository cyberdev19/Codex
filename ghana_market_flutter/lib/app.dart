import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/auth/screens/sign_in_screen.dart';
import 'features/home/screens/home_shell.dart';
import 'routes/app_routes.dart';

class GhanaMarketApp extends ConsumerWidget {
  const GhanaMarketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Makola Live',
      theme: AppTheme.light,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: authState.when(
        // A signed-in Firebase user enters the marketplace shell. A null user
        // means the visitor should authenticate before buying or chatting.
        data: (user) => user == null ? const SignInScreen() : const HomeShell(),
        loading: () => const _StartupScreen(),
        error: (_, __) => const SignInScreen(),
      ),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
