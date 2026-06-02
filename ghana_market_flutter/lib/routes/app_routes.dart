import 'package:flutter/material.dart';

import '../features/auth/screens/sign_in_screen.dart';
import '../features/auth/screens/sign_up_screen.dart';
import '../features/home/screens/home_shell.dart';
import '../features/settings/screens/settings_page.dart';

class AppRoutes {
  const AppRoutes._();

  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const home = '/home';
  static const settings = '/settings';

  static Route<void> onGenerateRoute(RouteSettings settings) {
    final Widget screen;

    switch (settings.name) {
      case AppRoutes.signUp:
        screen = const SignUpScreen();
        break;
      case AppRoutes.home:
        screen = const HomeShell();
        break;
      case AppRoutes.settings:
        screen = const SettingsPage();
        break;
      case AppRoutes.signIn:
      default:
        screen = const SignInScreen();
        break;
    }

    return MaterialPageRoute(builder: (_) => screen, settings: settings);
  }
}
