class AppConstants {
  AppConstants._();

  static const String appName = 'MiPromo';
  static const String appTagline = 'Anuario Vivo de tu Promoción';
  static const String authorName = 'Abel Daza';
  static const String supportWhatsApp = '+51 994447715';
  static const String supportWhatsAppClean = '51994447715';

  // Límites de compresión para ahorrar datos móviles en gama media/baja
  static const int maxImageDimension = 1280;
  static const int imageCompressQuality = 75;

  // Variables de entorno opcionales para Supabase (--dart-define)
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
