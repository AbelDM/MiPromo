/// Configuración de conexión a Supabase para MiPromo.
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = 'https://ngoznmjhhcpclyvrnjef.supabase.co';
  static const String anonKey =
      'sb_publishable_rPlgH3Yhb5Be_IYVY7U47g_DjAccb9P';

  // Deep link para OAuth (Google Sign-In en Android e iOS)
  static const String oauthRedirectUrl = 'pe.mipromo://login-callback/';

  // Buckets públicos en Supabase Storage
  static const String bucketFotosPerfil = 'fotos_perfil';
  static const String bucketGaleriaRecuerdos = 'galeria_recuerdos';
}
