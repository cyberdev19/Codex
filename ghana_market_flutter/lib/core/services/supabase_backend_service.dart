import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_bootstrap.dart';

class SupabaseBackendService {
  SupabaseClient? get client {
    if (!BackendBootstrap.supabaseReady) {
      return null;
    }

    return Supabase.instance.client;
  }

  bool get isReady => client != null;
}
