import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';

/// Capa de inicialización para Supabase.
/// Si no se pasan SUPABASE_URL y SUPABASE_ANON_KEY vía --dart-define,
/// la app funciona automáticamente en modo Demo con datos realistas de Perú.
class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;

  static bool get isReady => _initialized;

  static SupabaseClient? get client =>
      _initialized ? Supabase.instance.client : null;

  static Future<void> initializeIfConfigured() async {
    if (!AppConstants.isSupabaseConfigured) return;
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
    _initialized = true;
  }
}
