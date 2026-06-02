import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/services/backend_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Backend SDKs are initialized before the widget tree starts so providers can
  // safely read auth/session state during the first frame.
  await BackendBootstrap.initialize();

  runApp(
    // ProviderScope is Riverpod's root container. Every feature-level provider
    // below this point can share state without passing objects through widgets.
    const ProviderScope(child: GhanaMarketApp()),
  );
}
