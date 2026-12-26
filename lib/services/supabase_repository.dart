import 'dart:io';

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
  final String? miSeccionId;
  final List<Seccion> secciones;
  final List<Usuario> usuarios;
  final List<MiembroSeccion> miembros;
  final List<Evento> eventos;
  final List<AsistenciaEvento> asistencias;
  final List<Recuerdo> recuerdos;

  const PromoWorkspaceData({
    required this.usuarioActual,
    required this.needsOnboarding,
    this.colegio,
    this.promocion,
    this.miSeccionId,
    this.secciones = const [],
    this.usuarios = const [],
    this.miembros = const [],
    this.eventos = const [],
    this.asistencias = const [],
    this.recuerdos = const [],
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

/// Repositorio real contra Supabase (Auth, PostgREST y Storage).
class SupabaseRepository {
  SupabaseClient get _db => SupabaseService.client;

  User? get currentAuthUser => _db.auth.currentUser;

  // ===========================================================================
  // 1. AUTENTICACIÓN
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

    return _ensureUsuarioPerfil(authUser);
  }

  Future<void> signOut() async {
    await _db.auth.signOut();
  }

  Future<Usuario> _ensureUsuarioPerfil(User authUser) async {
    final existing = await _db
        .from('usuarios')
        .select()
        .eq('id', authUser.id)
        .maybeSingle();

    if (existing != null) {
      return Usuario.fromJson(existing);
    }

    final fallbackName =
        (authUser.userMetadata?['nombre_completo'] as String?)?.trim() ??
            (authUser.email?.split('@').first ?? 'Exalumno');

    final created = await _db
        .from('usuarios')
        .insert({
          'id': authUser.id,
          'nombre_completo': fallbackName,
          'correo': (authUser.email ?? '').toLowerCase(),
          'estado_verificacion': 'pendiente',
          'mostrar_ocupacion': true,
          'mostrar_ciudad': true,
          'mostrar_whatsapp': false,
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
      rows = await _db.from('colegios').select().order('nombre').limit(20);
    } else {
      rows = await _db
          .from('colegios')
          .select()
          .ilike('nombre', '%$trimmed%')
          .order('nombre')
          .limit(20);
    }
    return rows
        .map((e) => Colegio.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<OnboardingResult> completarOnboarding({
    required String nombreColegio,
    required String ciudadColegio,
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

    // 1) Buscar o crear Colegio
    final colegioMatch = await _db
        .from('colegios')
        .select()
        .ilike('nombre', cleanColegio)
        .limit(1)
        .maybeSingle();

    final Map<String, dynamic> colegioRow;
    if (colegioMatch != null) {
      colegioRow = Map<String, dynamic>.from(colegioMatch);
    } else {
      final inserted = await _db
          .from('colegios')
          .insert({
            'nombre': cleanColegio,
            'ciudad': cleanCiudad,
            'verificado': false,
          })
          .select()
          .single();
      colegioRow = Map<String, dynamic>.from(inserted);
    }
    final colegio = Colegio.fromJson(colegioRow);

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
            'anio_egreso': anioEgreso,
            'nombre_promo': cleanPromo,
          })
          .select()
          .single();
      promoRow = Map<String, dynamic>.from(inserted);
    }
    final promocion = Promocion.fromJson(promoRow);

    // 3) Buscar o crear Sección
    final seccionMatch = await _db
        .from('secciones')
        .select()
        .eq('promocion_id', promocion.id)
        .ilike('nombre_seccion', cleanSeccion)
        .limit(1)
        .maybeSingle();

    if (seccionMatch != null) {
      // Sección ya existe -> miembro en estado pendiente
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
      // Sección nueva -> usuario se convierte en primer Delegado y queda aprobado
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
  // 3. CARGA COMPLETA DEL WORKSPACE DE LA PROMOCIÓN
  // ===========================================================================

  Future<PromoWorkspaceData> cargarWorkspaceActual() async {
    final authUser = currentAuthUser;
    if (authUser == null) {
      throw Exception('No hay sesión activa.');
    }

    final usuario = await _ensureUsuarioPerfil(authUser);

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

    // Cargar sección, promoción y colegio del usuario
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

    // Si aún está pendiente o rechazado, no cargamos datos privados de la promo
    if (usuario.estadoVerificacion != EstadoVerificacion.aprobado) {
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

    // Cargar todas las secciones de la promoción
    final seccionesRaw = await _db
        .from('secciones')
        .select()
        .eq('promocion_id', promocion.id)
        .order('nombre_seccion');
    final secciones = seccionesRaw
        .map((e) => Seccion.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final seccionIds = secciones.map((s) => s.id).toList();

    // Cargar miembros de esas secciones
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

    // Cargar perfiles visibles (RLS garantiza solo misma promoción)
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

    // Cargar eventos de la promoción
    final eventosRaw = await _db
        .from('eventos')
        .select()
        .eq('promocion_id', promocion.id)
        .order('fecha', ascending: true);
    final eventos = eventosRaw
        .map((e) => Evento.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final eventoIds = eventos.map((e) => e.id).toList();

    // Cargar asistencias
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

    // Cargar galería de recuerdos
    final recuerdosRaw = await _db
        .from('galeria_recuerdos')
        .select('*, usuarios(nombre_completo)')
        .eq('promocion_id', promocion.id)
        .order('created_at', ascending: false);
    final recuerdos = recuerdosRaw
        .map((e) => Recuerdo.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return PromoWorkspaceData(
      usuarioActual: usuario,
      needsOnboarding: false,
      colegio: colegio,
      promocion: promocion,
      miSeccionId: miSeccionId,
      secciones: secciones,
      usuarios: usuarios,
      miembros: miembros,
      eventos: eventos,
      asistencias: asistencias,
      recuerdos: recuerdos,
    );
  }

  // ===========================================================================
  // 4. STORAGE (COMPRESIÓN + SUBIDA) Y TABLAS ASOCIADAS
  // ===========================================================================

  /// Comprime localmente y sube la foto al bucket público `fotos_perfil`,
  /// guardando la URL pública en `usuarios.foto_actual_url` o `foto_escolar_url`.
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

  /// Comprime localmente y sube una foto al bucket público `galeria_recuerdos`,
  /// registrando la fila en la tabla `galeria_recuerdos`.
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

    final compressed = await ImageCompressionService.compressImage(file);
    final bytes = await compressed.readAsBytes();
    final path =
        '$promocionId/${authUser.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    await _db.storage.from(SupabaseConfig.bucketGaleriaRecuerdos).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );

    final publicUrl = _db.storage
        .from(SupabaseConfig.bucketGaleriaRecuerdos)
        .getPublicUrl(path);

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
  // 5. EVENTOS, RSVP, PERFIL Y PANEL DE DELEGADO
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
    String? seccionId,
    required String tutorNombre,
  }) async {
    await _db.from('promociones').update({
      'nombre_promo': nombrePromo.trim(),
      'himno_o_cancion': himnoOCancion.trim(),
    }).eq('id', promocionId);

    if (seccionId != null) {
      await _db.from('secciones').update({
        'tutor_nombre': tutorNombre.trim(),
      }).eq('id', seccionId);
    }
  }

  // ===========================================================================
  // 6. PANEL GLOBAL DE ADMINISTRADOR
  // ===========================================================================

  Future<AdminDashboardData> cargarDashboardAdmin() async {
    final colegiosRaw = await _db.from('colegios').select().order('nombre');
    final promosRaw = await _db
        .from('promociones')
        .select()
        .order('anio_egreso', ascending: false);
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

  Future<void> actualizarVerificacionColegio({
    required String colegioId,
    required bool verificado,
  }) async {
    await _db
        .from('colegios')
        .update({'verificado': verificado}).eq('id', colegioId);
  }
}
