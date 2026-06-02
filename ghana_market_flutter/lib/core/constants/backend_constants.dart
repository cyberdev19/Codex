class BackendConstants {
  const BackendConstants._();

  // Firebase is configured through FlutterFire-generated platform files:
  // android/app/google-services.json, ios/Runner/GoogleService-Info.plist, etc.
  // Run `flutterfire configure` after creating the Firebase project.

  // Supabase is optional for now. Fill these from build-time environment values
  // or a secure config system before using Supabase storage/realtime in prod.
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
