import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/models.dart';
import 'image_compression_service.dart';
import 'supabase_service.dart';

class OnboardingResult {
  final bool creadoComoDelegado;
  final Colegio colegio;
  final Promocion promocion;
  final Seccion seccion;

  const OnboardingResult({
    required this.creadoComoDelegado,
    required this.colegio,
    required this.promocion,
    required this.seccion,
  });
}

class PromoWorkspaceData {
  final Usuario usuarioActual;
  final bool needsOnboarding;
  final Colegio? colegio;
  final Promocion? promocion;
  final List<Promocion> promocionesDelColegio;
  final String? miSeccionId;
  final List<Seccion> secciones;
  final List<Usuario> usuarios;
  final List<MiembroSeccion> miembros;
  final List<Evento> eventos;
  final List<AsistenciaEvento> asistencias;
  final List<Recuerdo> recuerdos;
  final List<Publicacion> publicaciones;

  const PromoWorkspaceData({
    required this.usuarioActual,
    required this.needsOnboarding,
    this.colegio,
    this.promocion,
    this.promocionesDelColegio = const [],
    this.miSeccionId,
    this.secciones = const [],
    this.usuarios = const [],
    this.miembros = const [],
    this.eventos = const [],
    this.asistencias = const [],
    this.recuerdos = const [],
    this.publicaciones = const [],
  });
}

class AdminDashboardData {
  final List<Colegio> colegios;
  final List<Promocion> promociones;
  final List<Usuario> usuarios;

  const AdminDashboardData({
    required this.colegios,
    required this.promociones,
    required this.usuarios,
  });
}

/// Repositorio real contra Supabase (Auth, Google OAuth, PostgREST y Storage).
class SupabaseRepository {
  SupabaseClient get _db => SupabaseService.client;

  User? get currentAuthUser => _db.auth.currentUser;

  Stream<AuthState> get authStateChanges => _db.auth.onAuthStateChange;

  // ===========================================================================
  // 1. AUTENTICACIÓN (CORREO Y GOOGLE OAUTH)
  // ===========================================================================

  Future<Usuario> signUp({
    required String nombreCompleto,
    required String correo,
    required String password,
  }) async {
    final response = await _db.auth.signUp(
      email: correo.trim(),
      password: password,
      data: {'nombre_completo': nombreCompleto.trim()},
    );

    final authUser = response.user;
    if (authUser == null) {
      throw Exception('No se pudo completar el registro. Intenta nuevamente.');
    }

    if (response.session == null) {
      throw Exception(
        'Cuenta creada. Revisa tu correo para confirmar tu cuenta y luego inicia sesión.',
      );
    }

    final perfilMap = {
      'id': authUser.id,
      'nombre_completo': nombreCompleto.trim(),
      'correo': correo.trim().toLowerCase(),
      'estado_verificacion': 'pendiente',
      'mostrar_ocupacion': true,
      'mostrar_ciudad': true,
      'mostrar_whatsapp': false,
      'rol_global': 'usuario',
    };

    final inserted = await _db
        .from('usuarios')
        .upsert(perfilMap, onConflict: 'id')
        .select()
        .single();

    return Usuario.fromJson(inserted);
  }

  Future<Usuario> signIn({
    required String correo,
    required String password,
  }) async {
    final response = await _db.auth.signInWithPassword(
      email: correo.trim(),
      password: password,
    );

    final authUser = response.user;
    if (authUser == null) {
      throw Exception('Credenciales inválidas.');
    }

    return ensureUsuarioPerfil(authUser);
  }

  /// Inicia el flujo de autenticación con Google vía Supabase Auth OAuth.
  Future<void> signInWithGoogle() async {
    await _db.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : SupabaseConfig.oauthRedirectUrl,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  Future<void> signOut() async {
    await _db.auth.signOut();
  }

  /// Verifica si el usuario autenticado (ej. Google por primera vez) existe en
  /// `public.usuarios`; si es nuevo, crea su perfil con su nombre y foto de Google.
  Future<Usuario> ensureUsuarioPerfil(User authUser) async {
    final existing = await _db
        .from('usuarios')
        .select()
        .eq('id', authUser.id)
        .maybeSingle();

    if (existing != null) {
      return Usuario.fromJson(existing);
    }

    final meta = authUser.userMetadata ?? const <String, dynamic>{};
    final googleName = (meta['full_name'] as String?)?.trim() ??
        (meta['name'] as String?)?.trim() ??
        (meta['nombre_completo'] as String?)?.trim();
    final fallbackName = (googleName != null && googleName.isNotEmpty)
        ? googleName
        : (authUser.email?.split('@').first ?? 'Exalumno');

    final googlePhoto = (meta['avatar_url'] as String?)?.trim() ??
        (meta['picture'] as String?)?.trim();

    final created = await _db
        .from('usuarios')
        .insert({
          'id': authUser.id,
          'nombre_completo': fallbackName,
          'correo': (authUser.email ?? '').toLowerCase(),
          'foto_actual_url': googlePhoto,
          'estado_verificacion': 'pendiente',
          'mostrar_ocupacion': true,
          'mostrar_ciudad': true,
          'mostrar_whatsapp': false,
          'rol_global': 'usuario',
        })
        .select()
        .single();

    return Usuario.fromJson(created);
  }

  // ===========================================================================
  // 2. ONBOARDING JERÁRQUICO: Colegio > Año > Promoción > Sección
  // ===========================================================================

  Future<List<Colegio>> buscarColegios([String query = '']) async {
    final trimmed = query.trim();
    final List<dynamic> rows;
    if (trimmed.isEmpty) {
      rows = await _db.from('colegios').select().order('nombre').limit(50);
    } else {
      rows = await _db
          .from('colegios')
          .select()
          .ilike('nombre', '%$trimmed%')
          .order('nombre')
          .limit(50);
    }
    return rows
        .map((e) => Colegio.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<OnboardingResult> completarOnboarding({
    Colegio? colegioSeleccionado,
    required String nombreColegio,
    required String ciudadColegio,
    int? anioInicio,
    required int anioEgreso,
    required String nombrePromo,
    required String nombreSeccion,
  }) async {
    final authUser = currentAuthUser;
    if (authUser == null) {
      throw Exception('Debes iniciar sesión primero.');
    }

    final cleanColegio = nombreColegio.trim();
    final cleanCiudad =
        ciudadColegio.trim().isEmpty ? 'Lima, Perú' : ciudadColegio.trim();
    final cleanPromo = nombrePromo.trim().isEmpty
        ? 'Promoción $anioEgreso'
        : nombrePromo.trim();
    final cleanSeccion = nombreSeccion.trim();

    // 1) Resolver Colegio (seleccionado o búsqueda exacta; creación solo permitida a admin por RLS)
    Colegio colegio;
    if (colegioSeleccionado != null) {
      colegio = colegioSeleccionado;
    } else {
      final colegioMatch = await _db
          .from('colegios')
          .select()
          .ilike('nombre', cleanColegio)
          .limit(1)
          .maybeSingle();

      if (colegioMatch != null) {
        colegio = Colegio.fromJson(Map<String, dynamic>.from(colegioMatch));
      } else {
        try {
          final inserted = await _db
              .from('colegios')
              .insert({
                'nombre': cleanColegio,
                'ciudad': cleanCiudad,
                'verificado': false,
              })
              .select()
              .single();
          colegio = Colegio.fromJson(Map<String, dynamic>.from(inserted));
        } on PostgrestException {
          throw Exception(
            'Tu colegio aún no está registrado. Solicita a un Administrador que lo dé de alta o selecciona un colegio de la lista.',
          );
        }
      }
    }

    // 2) Buscar o crear Promoción (Colegio + Año)
    final promoMatch = await _db
        .from('promociones')
        .select()
        .eq('colegio_id', colegio.id)
        .eq('anio_egreso', anioEgreso)
        .maybeSingle();

    final Map<String, dynamic> promoRow;
    if (promoMatch != null) {
      promoRow = Map<String, dynamic>.from(promoMatch);
    } else {
      final inserted = await _db
          .from('promociones')
          .insert({
            'colegio_id': colegio.id,
            'anio_inicio': anioInicio ?? (anioEgreso - 4),
            'anio_egreso': anioEgreso,
            'nombre_promo': cleanPromo,
          })
          .select()
          .single();
      promoRow = Map<String, dynamic>.from(inserted);
    }
    final promocion = Promocion.fromJson(promoRow);

    // 3) Buscar o crear Sección (sin límite de secciones por promoción)
    final seccionMatch = await _db
        .from('secciones')
        .select()
        .eq('promocion_id', promocion.id)
        .ilike('nombre_seccion', cleanSeccion)
        .limit(1)
        .maybeSingle();

    if (seccionMatch != null) {
      final seccion = Seccion.fromJson(Map<String, dynamic>.from(seccionMatch));

      await _db.from('miembros_seccion').upsert(
        {
          'usuario_id': authUser.id,
          'seccion_id': seccion.id,
          'rol': 'miembro',
        },
        onConflict: 'usuario_id,seccion_id',
      );

      await _db
          .from('usuarios')
          .update({'estado_verificacion': 'pendiente'}).eq('id', authUser.id);

      return OnboardingResult(
        creadoComoDelegado: false,
        colegio: colegio,
        promocion: promocion,
        seccion: seccion,
      );
    } else {
      final insertedSeccion = await _db
          .from('secciones')
          .insert({
            'promocion_id': promocion.id,
            'nombre_seccion': cleanSeccion,
            'delegado_user_id': authUser.id,
          })
          .select()
          .single();
      final seccion =
          Seccion.fromJson(Map<String, dynamic>.from(insertedSeccion));

      await _db.from('miembros_seccion').upsert(
        {
          'usuario_id': authUser.id,
          'seccion_id': seccion.id,
          'rol': 'delegado',
        },
        onConflict: 'usuario_id,seccion_id',
      );

      await _db
          .from('usuarios')
          .update({'estado_verificacion': 'aprobado'}).eq('id', authUser.id);

      return OnboardingResult(
        creadoComoDelegado: true,
        colegio: colegio,
        promocion: promocion,
        seccion: seccion,
      );
    }
  }

  // ===========================================================================
  // 3. CARGA COMPLETA DEL WORKSPACE DE LA PROMOCIÓN Y MUROS
  // ===========================================================================

  Future<PromoWorkspaceData> cargarWorkspaceActual() async {
    final authUser = currentAuthUser;
    if (authUser == null) {
      throw Exception('No hay sesión activa.');
    }

    final usuario = await ensureUsuarioPerfil(authUser);

    final miMembresia = await _db
        .from('miembros_seccion')
        .select()
        .eq('usuario_id', authUser.id)
        .limit(1)
        .maybeSingle();

    if (miMembresia == null) {
      return PromoWorkspaceData(
        usuarioActual: usuario,
        needsOnboarding: true,
      );
    }

    final miSeccionId = miMembresia['seccion_id'] as String;

    final seccionRow = await _db
        .from('secciones')
        .select()
        .eq('id', miSeccionId)
        .maybeSingle();

    if (seccionRow == null) {
      return PromoWorkspaceData(
        usuarioActual: usuario,
        needsOnboarding: false,
        miSeccionId: miSeccionId,
      );
    }

    final miSeccion = Seccion.fromJson(Map<String, dynamic>.from(seccionRow));

    final promoRow = await _db
        .from('promociones')
        .select()
        .eq('id', miSeccion.promocionId)
        .maybeSingle();

    if (promoRow == null) {
      return PromoWorkspaceData(
        usuarioActual: usuario,
        needsOnboarding: false,
        miSeccionId: miSeccionId,
        secciones: [miSeccion],
      );
    }

    final promocion = Promocion.fromJson(Map<String, dynamic>.from(promoRow));

    final colegioRow = await _db
        .from('colegios')
        .select()
        .eq('id', promocion.colegioId)
        .maybeSingle();

    final colegio = colegioRow != null
        ? Colegio.fromJson(Map<String, dynamic>.from(colegioRow))
        : null;

    if (usuario.estadoVerificacion != EstadoVerificacion.aprobado &&
        !usuario.esAdmin) {
      return PromoWorkspaceData(
        usuarioActual: usuario,
        needsOnboarding: false,
        colegio: colegio,
        promocion: promocion,
        miSeccionId: miSeccionId,
        secciones: [miSeccion],
        miembros: [
          MiembroSeccion.fromJson(Map<String, dynamic>.from(miMembresia)),
        ],
      );
    }

    // Todas las promociones del colegio ordenadas cronológicamente por año
    final promosColegioRaw = colegio == null
        ? <dynamic>[]
        : await _db
            .from('promociones')
            .select()
            .eq('colegio_id', colegio.id)
            .order('anio_egreso', ascending: true);
    final promocionesDelColegio = promosColegioRaw
        .map((e) => Promocion.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    // Todas las secciones de la promoción actual (soporta 16+ sin límite)
    final seccionesRaw = await _db
        .from('secciones')
        .select()
        .eq('promocion_id', promocion.id)
        .order('nombre_seccion');
    final secciones = seccionesRaw
        .map((e) => Seccion.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final seccionIds = secciones.map((s) => s.id).toList();

    final miembrosRaw = seccionIds.isEmpty
        ? <dynamic>[]
        : await _db
            .from('miembros_seccion')
            .select()
            .inFilter('seccion_id', seccionIds);
    final miembros = miembrosRaw
        .map(
          (e) => MiembroSeccion.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();

    final userIds = miembros.map((m) => m.usuarioId).toSet().toList();

    final usuariosRaw = userIds.isEmpty
        ? <dynamic>[]
        : await _db
            .from('usuarios')
            .select()
            .inFilter('id', userIds)
            .order('nombre_completo');
    final usuarios = usuariosRaw
        .map((e) => Usuario.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final eventosRaw = await _db
        .from('eventos')
        .select()
        .eq('promocion_id', promocion.id)
        .order('fecha', ascending: true);
    final eventos = eventosRaw
        .map((e) => Evento.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final eventoIds = eventos.map((e) => e.id).toList();

    final asistenciasRaw = eventoIds.isEmpty
        ? <dynamic>[]
        : await _db
            .from('asistencia_eventos')
            .select()
            .inFilter('evento_id', eventoIds);
    final asistencias = asistenciasRaw
        .map(
          (e) => AsistenciaEvento.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();

    final recuerdosRaw = await _db
        .from('galeria_recuerdos')
        .select('*, usuarios(nombre_completo)')
        .eq('promocion_id', promocion.id)
        .order('created_at', ascending: false);
    final recuerdos = recuerdosRaw
        .map((e) => Recuerdo.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    // Publicaciones visibles del colegio, promociones y mi sección (filtradas por RLS)
    final publicacionesRaw = colegio == null
        ? <dynamic>[]
        : await _db
            .from('publicaciones')
            .select('*, usuarios(nombre_completo, foto_actual_url)')
            .eq('colegio_id', colegio.id)
            .order('es_fijado', ascending: false)
            .order('created_at', ascending: false)
            .limit(100);
    final publicaciones = publicacionesRaw
        .map((e) => Publicacion.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return PromoWorkspaceData(
      usuarioActual: usuario,
      needsOnboarding: false,
      colegio: colegio,
      promocion: promocion,
      promocionesDelColegio: promocionesDelColegio,
      miSeccionId: miSeccionId,
      secciones: secciones,
      usuarios: usuarios,
      miembros: miembros,
      eventos: eventos,
      asistencias: asistencias,
      recuerdos: recuerdos,
      publicaciones: publicaciones,
    );
  }

  // ===========================================================================
  // 4. STORAGE (COMPRESIÓN + SUBIDA) Y TABLAS ASOCIADAS
  // ===========================================================================

  Future<String> subirFotoPerfil({
    required File file,
    required bool esFotoEscolar,
  }) async {
    final authUser = currentAuthUser;
    if (authUser == null) throw Exception('Sesión no activa.');

    final compressed = await ImageCompressionService.compressImage(file);
    final bytes = await compressed.readAsBytes();
    final tipo = esFotoEscolar ? 'escolar' : 'actual';
    final path =
        '${authUser.id}/${tipo}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    await _db.storage.from(SupabaseConfig.bucketFotosPerfil).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: true,
          ),
        );

    final publicUrl =
        _db.storage.from(SupabaseConfig.bucketFotosPerfil).getPublicUrl(path);

    final column = esFotoEscolar ? 'foto_escolar_url' : 'foto_actual_url';
    await _db.from('usuarios').update({
      column: publicUrl,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', authUser.id);

    return publicUrl;
  }

  Future<String> _subirImagenGaleria({
    required File file,
    required String carpeta,
  }) async {
    final authUser = currentAuthUser;
    if (authUser == null) throw Exception('Sesión no activa.');

    final compressed = await ImageCompressionService.compressImage(file);
    final bytes = await compressed.readAsBytes();
    final path =
        '$carpeta/${authUser.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    await _db.storage.from(SupabaseConfig.bucketGaleriaRecuerdos).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );

    return _db.storage
        .from(SupabaseConfig.bucketGaleriaRecuerdos)
        .getPublicUrl(path);
  }

  Future<Recuerdo> subirRecuerdo({
    required File file,
    required String promocionId,
    String? seccionId,
    required CategoriaRecuerdo categoria,
    required String descripcionCorta,
    required int anioFoto,
    required String autorNombre,
  }) async {
    final authUser = currentAuthUser;
    if (authUser == null) throw Exception('Sesión no activa.');

    final publicUrl = await _subirImagenGaleria(
      file: file,
      carpeta: promocionId,
    );

    final inserted = await _db
        .from('galeria_recuerdos')
        .insert({
          'promocion_id': promocionId,
          'seccion_id': seccionId,
          'usuario_id': authUser.id,
          'imagen_url': publicUrl,
          'categoria': Recuerdo.categoriaToDb(categoria),
          'descripcion_corta': descripcionCorta.trim(),
          'anio_foto': anioFoto,
        })
        .select()
        .single();

    return Recuerdo.fromJson(
      Map<String, dynamic>.from(inserted),
      autorNombreFallback: autorNombre,
    );
  }

  // ===========================================================================
  // 5. SISTEMA DE MUROS (PUBLICACIONES Y ANUNCIOS DEL DELEGADO)
  // ===========================================================================

  Future<Publicacion> crearPublicacion({
    required String colegioId,
    String? promocionId,
    String? seccionId,
    required AlcancePublicacion alcance,
    required TipoPublicacion tipo,
    required bool esFijado,
    required String contenido,
    File? imagenFile,
    required String autorNombre,
    String? autorFotoUrl,
  }) async {
    final authUser = currentAuthUser;
    if (authUser == null) throw Exception('Sesión no activa.');

    String? imagenUrl;
    if (imagenFile != null) {
      imagenUrl = await _subirImagenGaleria(
        file: imagenFile,
        carpeta: 'muros_$colegioId',
      );
    }

    final inserted = await _db
        .from('publicaciones')
        .insert({
          'colegio_id': colegioId,
          'promocion_id': promocionId,
          'seccion_id': seccionId,
          'usuario_id': authUser.id,
          'alcance': Publicacion.alcanceToDb(alcance),
          'tipo': Publicacion.tipoToDb(tipo),
          'es_fijado': esFijado,
          'contenido': contenido.trim(),
          'imagen_url': imagenUrl,
        })
        .select()
        .single();

    return Publicacion.fromJson(
      Map<String, dynamic>.from(inserted),
      autorNombreFallback: autorNombre,
      autorFotoFallback: autorFotoUrl,
    );
  }

  Future<void> eliminarPublicacion(String publicacionId) async {
    await _db.from('publicaciones').delete().eq('id', publicacionId);
  }

  // ===========================================================================
  // 6. EVENTOS, RSVP, PERFIL Y PANEL DE DELEGADO
  // ===========================================================================

  Future<void> guardarAsistencia({
    required String eventoId,
    required EstadoAsistencia estado,
  }) async {
    final authUser = currentAuthUser;
    if (authUser == null) throw Exception('Sesión no activa.');

    await _db.from('asistencia_eventos').upsert(
      {
        'evento_id': eventoId,
        'usuario_id': authUser.id,
        'estado': AsistenciaEvento.estadoToDb(estado),
        'updated_at': DateTime.now().toIso8601String(),
      },
      onConflict: 'evento_id,usuario_id',
    );
  }

  Future<Evento> crearEvento({
    required String promocionId,
    String? seccionId,
    required String titulo,
    required DateTime fecha,
    required String lugar,
    required String descripcion,
  }) async {
    final authUser = currentAuthUser;
    if (authUser == null) throw Exception('Sesión no activa.');

    final inserted = await _db
        .from('eventos')
        .insert({
          'promocion_id': promocionId,
          'seccion_id': seccionId,
          'titulo': titulo.trim(),
          'fecha': fecha.toUtc().toIso8601String(),
          'lugar': lugar.trim(),
          'descripcion': descripcion.trim(),
          'creado_por': authUser.id,
        })
        .select()
        .single();

    return Evento.fromJson(Map<String, dynamic>.from(inserted));
  }

  Future<Usuario> actualizarPerfil({
    required String nombreCompleto,
    String? ocupacion,
    String? ciudadActual,
    String? whatsapp,
    required bool mostrarOcupacion,
    required bool mostrarCiudad,
    required bool mostrarWhatsapp,
  }) async {
    final authUser = currentAuthUser;
    if (authUser == null) throw Exception('Sesión no activa.');

    final updated = await _db
        .from('usuarios')
        .update({
          'nombre_completo': nombreCompleto.trim(),
          'ocupacion': ocupacion?.trim(),
          'ciudad_actual': ciudadActual?.trim(),
          'whatsapp': whatsapp?.trim(),
          'mostrar_ocupacion': mostrarOcupacion,
          'mostrar_ciudad': mostrarCiudad,
          'mostrar_whatsapp': mostrarWhatsapp,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', authUser.id)
        .select()
        .single();

    return Usuario.fromJson(Map<String, dynamic>.from(updated));
  }

  Future<void> resolverSolicitud({
    required String usuarioId,
    required bool aprobar,
  }) async {
    await _db.from('usuarios').update({
      'estado_verificacion': aprobar ? 'aprobado' : 'rechazado',
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', usuarioId);
  }

  Future<void> actualizarDatosPromocionYSeccion({
    required String promocionId,
    required String nombrePromo,
    required String himnoOCancion,
    int? anioInicio,
    String? seccionId,
    required String tutorNombre,
    String? whatsappGroupUrl,
  }) async {
    await _db.from('promociones').update({
      'nombre_promo': nombrePromo.trim(),
      'himno_o_cancion': himnoOCancion.trim(),
      if (anioInicio != null) 'anio_inicio': anioInicio,
    }).eq('id', promocionId);

    if (seccionId != null) {
      await _db.from('secciones').update({
        'tutor_nombre': tutorNombre.trim(),
        'whatsapp_group_url': (whatsappGroupUrl?.trim().isEmpty ?? true)
            ? null
            : whatsappGroupUrl!.trim(),
      }).eq('id', seccionId);
    }
  }

  // ===========================================================================
  // 7. PANEL GLOBAL DE ADMINISTRADOR (GESTIÓN COMPLETA DE COLEGIOS)
  // ===========================================================================

  Future<AdminDashboardData> cargarDashboardAdmin() async {
    final colegiosRaw = await _db.from('colegios').select().order('nombre');
    final promosRaw = await _db
        .from('promociones')
        .select()
        .order('anio_egreso', ascending: true);
    final usuariosRaw =
        await _db.from('usuarios').select().order('created_at', ascending: false);

    return AdminDashboardData(
      colegios: colegiosRaw
          .map((e) => Colegio.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      promociones: promosRaw
          .map((e) => Promocion.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      usuarios: usuariosRaw
          .map((e) => Usuario.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Future<Colegio> crearColegio(Colegio colegio) async {
    final inserted = await _db
        .from('colegios')
        .insert(colegio.toJson())
        .select()
        .single();
    return Colegio.fromJson(Map<String, dynamic>.from(inserted));
  }

  Future<Colegio> actualizarColegio(Colegio colegio) async {
    final updated = await _db
        .from('colegios')
        .update(colegio.toJson())
        .eq('id', colegio.id)
        .select()
        .single();
    return Colegio.fromJson(Map<String, dynamic>.from(updated));
  }

  Future<void> actualizarVerificacionColegio({
    required String colegioId,
    required bool verificado,
  }) async {
    await _db
        .from('colegios')
        .update({'verificado': verificado}).eq('id', colegioId);
  }
}
