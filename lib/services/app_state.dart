import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';
import 'supabase_repository.dart';

/// Estado global de MiPromo conectado a Supabase (Auth, Google OAuth, PostgREST y Storage).
class AppState extends ChangeNotifier {
  final SupabaseRepository _repo = SupabaseRepository();
  StreamSubscription<AuthState>? _authSub;

  bool _initializing = true;
  bool _busy = false;
  String? _errorMessage;

  bool _isAuthenticated = false;
  bool _needsOnboarding = false;

  Colegio? _colegioActual;
  Promocion? _promocionActual;
  List<Promocion> _promocionesDelColegio = [];
  List<Seccion> _secciones = [];
  List<Usuario> _usuarios = [];
  List<MiembroSeccion> _miembros = [];
  List<Evento> _eventos = [];
  List<AsistenciaEvento> _asistencias = [];
  List<Recuerdo> _recuerdos = [];
  List<Publicacion> _publicaciones = [];

  Usuario? _usuarioActual;
  String? _seccionActualId;

  // Estado del Panel de Administración global
  List<Colegio> _adminColegios = [];
  List<Promocion> _adminPromociones = [];
  List<Usuario> _adminUsuarios = [];

  // Getters de estado
  bool get isInitializing => _initializing;
  bool get isBusy => _busy;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  bool get needsOnboarding => _needsOnboarding;
  bool get isPendingApproval =>
      _usuarioActual?.estadoVerificacion == EstadoVerificacion.pendiente;
  bool get isRejected =>
      _usuarioActual?.estadoVerificacion == EstadoVerificacion.rechazado;
  bool get esAdmin => _usuarioActual?.esAdmin ?? false;

  Colegio get colegioActual =>
      _colegioActual ??
      const Colegio(id: '', nombre: 'Mi Colegio', ciudad: 'Perú');

  Promocion get promocionActual =>
      _promocionActual ??
      Promocion(
        id: '',
        colegioId: '',
        anioEgreso: DateTime.now().year,
        nombrePromo: 'Mi Promoción',
      );

  List<Promocion> get promocionesDelColegio =>
      List.unmodifiable(_promocionesDelColegio);
  List<Seccion> get secciones => List.unmodifiable(_secciones);
  Usuario? get usuarioActual => _usuarioActual;

  Seccion? get miSeccion {
    if (_seccionActualId == null) return null;
    for (final s in _secciones) {
      if (s.id == _seccionActualId) return s;
    }
    return _secciones.isNotEmpty ? _secciones.first : null;
  }

  bool get esDelegado {
    final user = _usuarioActual;
    if (user == null) return false;
    return _miembros.any(
      (m) => m.usuarioId == user.id && m.rol == RolSeccion.delegado,
    );
  }

  List<Evento> get eventos => List.unmodifiable(_eventos);
  List<Recuerdo> get recuerdos => List.unmodifiable(_recuerdos);
  List<Publicacion> get publicaciones => List.unmodifiable(_publicaciones);

  List<Colegio> get adminColegios => List.unmodifiable(_adminColegios);
  List<Promocion> get adminPromociones => List.unmodifiable(_adminPromociones);
  List<Usuario> get adminUsuarios => List.unmodifiable(_adminUsuarios);
  List<Usuario> get adminSolicitudesPendientes => _adminUsuarios
      .where((u) => u.estadoVerificacion == EstadoVerificacion.pendiente)
      .toList();

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _formatError(Object e) {
    if (e is AuthException) return e.message;
    if (e is PostgrestException) return e.message;
    if (e is StorageException) return e.message;
    return e.toString().replaceFirst('Exception: ', '');
  }

  // ===========================================================================
  // INICIALIZACIÓN Y ESCUCHA DE OAUTH (GOOGLE SIGN-IN)
  // ===========================================================================

  Future<void> initializeSession() async {
    _initializing = true;
    notifyListeners();

    _authSub ??= _repo.authStateChanges.listen((authState) async {
      if (authState.event == AuthChangeEvent.signedIn && !_isAuthenticated) {
        _isAuthenticated = true;
        _busy = true;
        notifyListeners();
        try {
          await _loadWorkspaceInternal();
        } catch (e) {
          _errorMessage = _formatError(e);
        } finally {
          _busy = false;
          notifyListeners();
        }
      } else if (authState.event == AuthChangeEvent.signedOut &&
          _isAuthenticated) {
        _clearLocalState();
      }
    });

    try {
      if (_repo.currentAuthUser != null) {
        _isAuthenticated = true;
        await _loadWorkspaceInternal();
      } else {
        _isAuthenticated = false;
      }
    } catch (e) {
      _errorMessage = _formatError(e);
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  Future<void> refreshWorkspace() async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _loadWorkspaceInternal();
    } catch (e) {
      _errorMessage = _formatError(e);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _loadWorkspaceInternal() async {
    final data = await _repo.cargarWorkspaceActual();
    _usuarioActual = data.usuarioActual;
    _needsOnboarding = data.needsOnboarding;
    _colegioActual = data.colegio;
    _promocionActual = data.promocion;
    _promocionesDelColegio = List<Promocion>.from(data.promocionesDelColegio);
    _seccionActualId = data.miSeccionId;
    _secciones = List<Seccion>.from(data.secciones);
    _usuarios = List<Usuario>.from(data.usuarios);
    _miembros = List<MiembroSeccion>.from(data.miembros);
    _eventos = List<Evento>.from(data.eventos);
    _asistencias = List<AsistenciaEvento>.from(data.asistencias);
    _recuerdos = List<Recuerdo>.from(data.recuerdos);
    _publicaciones = List<Publicacion>.from(data.publicaciones);

    if (_usuarioActual?.esAdmin ?? false) {
      final adminData = await _repo.cargarDashboardAdmin();
      _adminColegios = adminData.colegios;
      _adminPromociones = adminData.promociones;
      _adminUsuarios = adminData.usuarios;
    }
  }

  // ===========================================================================
  // AUTENTICACIÓN
  // ===========================================================================

  Future<bool> registerWithEmail({
    required String nombreCompleto,
    required String correo,
    required String password,
  }) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _usuarioActual = await _repo.signUp(
        nombreCompleto: nombreCompleto,
        correo: correo,
        password: password,
      );
      _isAuthenticated = true;
      _needsOnboarding = true;
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithEmail({
    required String correo,
    required String password,
  }) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.signIn(correo: correo, password: password);
      _isAuthenticated = true;
      await _loadWorkspaceInternal();
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle() async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.signInWithGoogle();
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _repo.signOut();
    } catch (_) {
      // Limpia el estado local incluso si no hay conexión
    }
    _clearLocalState();
  }

  void _clearLocalState() {
    _isAuthenticated = false;
    _needsOnboarding = false;
    _usuarioActual = null;
    _colegioActual = null;
    _promocionActual = null;
    _promocionesDelColegio = [];
    _seccionActualId = null;
    _secciones = [];
    _usuarios = [];
    _miembros = [];
    _eventos = [];
    _asistencias = [];
    _recuerdos = [];
    _publicaciones = [];
    _adminColegios = [];
    _adminPromociones = [];
    _adminUsuarios = [];
    _errorMessage = null;
    notifyListeners();
  }

  // ===========================================================================
  // ONBOARDING JERÁRQUICO
  // ===========================================================================

  Future<List<Colegio>> buscarColegios([String query = '']) async {
    try {
      return await _repo.buscarColegios(query);
    } catch (_) {
      return const [];
    }
  }

  Future<bool?> completeOnboarding({
    Colegio? colegioSeleccionado,
    required String nombreColegio,
    required String ciudadColegio,
    int? anioInicio,
    required int anioEgreso,
    required String nombrePromo,
    required String nombreSeccion,
  }) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repo.completarOnboarding(
        colegioSeleccionado: colegioSeleccionado,
        nombreColegio: nombreColegio,
        ciudadColegio: ciudadColegio,
        anioInicio: anioInicio,
        anioEgreso: anioEgreso,
        nombrePromo: nombrePromo,
        nombreSeccion: nombreSeccion,
      );
      await _loadWorkspaceInternal();
      return result.creadoComoDelegado;
    } catch (e) {
      _errorMessage = _formatError(e);
      return null;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // ANUARIO
  // ===========================================================================

  List<Usuario> getCompanerosPorSeccion(String seccionId) {
    final userIds = _miembros
        .where((m) => m.seccionId == seccionId)
        .map((m) => m.usuarioId)
        .toSet();
    return _usuarios
        .where(
          (u) =>
              userIds.contains(u.id) &&
              u.estadoVerificacion == EstadoVerificacion.aprobado,
        )
        .toList();
  }

  bool isUsuarioDelegadoDeSeccion(String usuarioId, String seccionId) {
    return _miembros.any(
      (m) =>
          m.usuarioId == usuarioId &&
          m.seccionId == seccionId &&
          m.rol == RolSeccion.delegado,
    );
  }

  bool esMiSeccionAprobada(String seccionId) {
    return _seccionActualId == seccionId &&
        (_usuarioActual?.estadoVerificacion == EstadoVerificacion.aprobado ||
            esAdmin);
  }

  // ===========================================================================
  // SISTEMA DE MUROS (COLEGIO / PROMOCIONES / MI SECCIÓN)
  // ===========================================================================

  List<Publicacion> getPublicacionesColegio() {
    return _publicaciones
        .where((p) => p.alcance == AlcancePublicacion.colegio)
        .toList();
  }

  List<Publicacion> getPublicacionesPromocion(String promocionId) {
    return _publicaciones
        .where(
          (p) =>
              p.alcance == AlcancePublicacion.promocion &&
              p.promocionId == promocionId,
        )
        .toList();
  }

  List<Publicacion> getPublicacionesMiSeccion() {
    final secId = _seccionActualId;
    if (secId == null) return const [];
    return _publicaciones
        .where(
          (p) =>
              p.alcance == AlcancePublicacion.seccion && p.seccionId == secId,
        )
        .toList();
  }

  Future<bool> crearPublicacion({
    required AlcancePublicacion alcance,
    required String contenido,
    String? promocionIdOverride,
    bool comoAnuncioOficial = false,
    bool replicarEnMuroColegio = false,
    File? imagenFile,
  }) async {
    final user = _usuarioActual;
    final col = _colegioActual;
    if (user == null || col == null) return false;

    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final puedeAnunciar = esDelegado || esAdmin;
      final tipo = (comoAnuncioOficial && puedeAnunciar)
          ? TipoPublicacion.anuncio
          : TipoPublicacion.publicacion;
      final esFijado = comoAnuncioOficial && puedeAnunciar;

      final pub = await _repo.crearPublicacion(
        colegioId: col.id,
        promocionId: promocionIdOverride ?? _promocionActual?.id,
        seccionId:
            alcance == AlcancePublicacion.seccion ? _seccionActualId : null,
        alcance: alcance,
        tipo: tipo,
        esFijado: esFijado,
        contenido: contenido,
        imagenFile: imagenFile,
        autorNombre: user.nombreCompleto,
        autorFotoUrl: user.fotoActualUrl,
      );
      _publicaciones.insert(0, pub);

      // Opción del Delegado: publicar anuncio oficial también en el muro general del colegio
      if (replicarEnMuroColegio &&
          puedeAnunciar &&
          alcance == AlcancePublicacion.seccion) {
        final pubColegio = await _repo.crearPublicacion(
          colegioId: col.id,
          promocionId: _promocionActual?.id,
          seccionId: _seccionActualId,
          alcance: AlcancePublicacion.colegio,
          tipo: TipoPublicacion.anuncio,
          esFijado: true,
          contenido: contenido,
          imagenFile: null,
          autorNombre: user.nombreCompleto,
          autorFotoUrl: user.fotoActualUrl,
        );
        _publicaciones.insert(0, pubColegio);
      }

      _ordenarPublicaciones();
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> eliminarPublicacion(String publicacionId) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repo.eliminarPublicacion(publicacionId);
      _publicaciones.removeWhere((p) => p.id == publicacionId);
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void _ordenarPublicaciones() {
    _publicaciones.sort((a, b) {
      if (a.esFijado != b.esFijado) return a.esFijado ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  // ===========================================================================
  // EVENTOS Y ASISTENCIA
  // ===========================================================================

  EstadoAsistencia? getMiAsistencia(String eventoId) {
    final user = _usuarioActual;
    if (user == null) return null;
    for (final a in _asistencias) {
      if (a.eventoId == eventoId && a.usuarioId == user.id) {
        return a.estado;
      }
    }
    return null;
  }

  int countAsistencia(String eventoId, EstadoAsistencia estado) {
    return _asistencias
        .where((a) => a.eventoId == eventoId && a.estado == estado)
        .length;
  }

  Future<void> setAsistencia(String eventoId, EstadoAsistencia estado) async {
    final user = _usuarioActual;
    if (user == null) return;

    _asistencias.removeWhere(
      (a) => a.eventoId == eventoId && a.usuarioId == user.id,
    );
    _asistencias.add(
      AsistenciaEvento(
        id: 'tmp-${DateTime.now().millisecondsSinceEpoch}',
        eventoId: eventoId,
        usuarioId: user.id,
        estado: estado,
      ),
    );
    notifyListeners();

    try {
      await _repo.guardarAsistencia(eventoId: eventoId, estado: estado);
    } catch (e) {
      _errorMessage = _formatError(e);
      await _loadWorkspaceInternal();
      notifyListeners();
    }
  }

  Future<bool> crearEvento({
    required String titulo,
    required DateTime fecha,
    required String lugar,
    required String descripcion,
  }) async {
    final promo = _promocionActual;
    if (promo == null) return false;

    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nuevo = await _repo.crearEvento(
        promocionId: promo.id,
        seccionId: _seccionActualId,
        titulo: titulo,
        fecha: fecha,
        lugar: lugar,
        descripcion: descripcion,
      );
      _eventos.add(nuevo);
      _eventos.sort((a, b) => a.fecha.compareTo(b.fecha));
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // GALERÍA DE RECUERDOS
  // ===========================================================================

  List<Recuerdo> getRecuerdosPorCategoria(CategoriaRecuerdo? categoria) {
    if (categoria == null) return List.unmodifiable(_recuerdos);
    return _recuerdos.where((r) => r.categoria == categoria).toList();
  }

  Future<bool> subirRecuerdo({
    required File file,
    required CategoriaRecuerdo categoria,
    required String descripcionCorta,
    required int anioFoto,
  }) async {
    final user = _usuarioActual;
    final promo = _promocionActual;
    if (user == null || promo == null) return false;

    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nuevo = await _repo.subirRecuerdo(
        file: file,
        promocionId: promo.id,
        seccionId: _seccionActualId,
        categoria: categoria,
        descripcionCorta: descripcionCorta,
        anioFoto: anioFoto,
        autorNombre: user.nombreCompleto,
      );
      _recuerdos.insert(0, nuevo);
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  // ===========================================================================
  // PERFIL Y PRIVACIDAD
  // ===========================================================================

  Future<bool> subirFotoPerfil({
    required File file,
    required bool esFotoEscolar,
  }) async {
    final user = _usuarioActual;
    if (user == null) return false;

    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = await _repo.subirFotoPerfil(
        file: file,
        esFotoEscolar: esFotoEscolar,
      );
      final actualizado = esFotoEscolar
          ? user.copyWith(fotoEscolarUrl: url)
          : user.copyWith(fotoActualUrl: url);
      _updateUserInList(actualizado);
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> actualizarPerfil({
    required String nombreCompleto,
    String? ocupacion,
    String? ciudadActual,
    String? whatsapp,
  }) async {
    final user = _usuarioActual;
    if (user == null) return false;

    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final actualizado = await _repo.actualizarPerfil(
        nombreCompleto: nombreCompleto,
        ocupacion: ocupacion,
        ciudadActual: ciudadActual,
        whatsapp: whatsapp,
        mostrarOcupacion: user.mostrarOcupacion,
        mostrarCiudad: user.mostrarCiudad,
        mostrarWhatsapp: user.mostrarWhatsapp,
      );
      _updateUserInList(actualizado);
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> togglePrivacidad({
    bool? mostrarOcupacion,
    bool? mostrarCiudad,
    bool? mostrarWhatsapp,
  }) async {
    final user = _usuarioActual;
    if (user == null) return;

    final optimista = user.copyWith(
      mostrarOcupacion: mostrarOcupacion,
      mostrarCiudad: mostrarCiudad,
      mostrarWhatsapp: mostrarWhatsapp,
    );
    _updateUserInList(optimista);
    notifyListeners();

    try {
      final guardado = await _repo.actualizarPerfil(
        nombreCompleto: optimista.nombreCompleto,
        ocupacion: optimista.ocupacion,
        ciudadActual: optimista.ciudadActual,
        whatsapp: optimista.whatsapp,
        mostrarOcupacion: optimista.mostrarOcupacion,
        mostrarCiudad: optimista.mostrarCiudad,
        mostrarWhatsapp: optimista.mostrarWhatsapp,
      );
      _updateUserInList(guardado);
    } catch (e) {
      _errorMessage = _formatError(e);
      _updateUserInList(user);
    }
    notifyListeners();
  }

  // ===========================================================================
  // PANEL DE DELEGADO Y ADMINISTRADOR
  // ===========================================================================

  List<Usuario> get solicitudesPendientes {
    final secId = _seccionActualId;
    if (secId == null) return const [];
    final userIds = _miembros
        .where((m) => m.seccionId == secId)
        .map((m) => m.usuarioId)
        .toSet();
    return _usuarios
        .where(
          (u) =>
              userIds.contains(u.id) &&
              u.estadoVerificacion == EstadoVerificacion.pendiente,
        )
        .toList();
  }

  Future<bool> resolverSolicitud(
    String usuarioId, {
    required bool aprobar,
  }) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.resolverSolicitud(usuarioId: usuarioId, aprobar: aprobar);
      final idx = _usuarios.indexWhere((u) => u.id == usuarioId);
      if (idx != -1) {
        _usuarios[idx] = _usuarios[idx].copyWith(
          estadoVerificacion: aprobar
              ? EstadoVerificacion.aprobado
              : EstadoVerificacion.rechazado,
        );
      }
      final adminIdx = _adminUsuarios.indexWhere((u) => u.id == usuarioId);
      if (adminIdx != -1) {
        _adminUsuarios[adminIdx] = _adminUsuarios[adminIdx].copyWith(
          estadoVerificacion: aprobar
              ? EstadoVerificacion.aprobado
              : EstadoVerificacion.rechazado,
        );
      }
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> actualizarDatosPromocionYSeccion({
    required String nombrePromo,
    required String himnoOCancion,
    int? anioInicio,
    required String tutorNombre,
    String? whatsappGroupUrl,
  }) async {
    final promo = _promocionActual;
    if (promo == null) return false;

    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.actualizarDatosPromocionYSeccion(
        promocionId: promo.id,
        nombrePromo: nombrePromo,
        himnoOCancion: himnoOCancion,
        anioInicio: anioInicio,
        seccionId: _seccionActualId,
        tutorNombre: tutorNombre,
        whatsappGroupUrl: whatsappGroupUrl,
      );
      _promocionActual = promo.copyWith(
        nombrePromo: nombrePromo.trim(),
        himnoOCancion: himnoOCancion.trim(),
        anioInicio: anioInicio,
      );
      if (_seccionActualId != null) {
        final idx = _secciones.indexWhere((s) => s.id == _seccionActualId);
        if (idx != -1) {
          _secciones[idx] = _secciones[idx].copyWith(
            tutorNombre: tutorNombre.trim(),
            whatsappGroupUrl: (whatsappGroupUrl?.trim().isEmpty ?? true)
                ? null
                : whatsappGroupUrl!.trim(),
          );
        }
      }
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> guardarColegioAdmin(Colegio colegio, {required bool esNuevo}) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (esNuevo) {
        final creado = await _repo.crearColegio(colegio);
        _adminColegios.add(creado);
        _adminColegios.sort((a, b) => a.nombre.compareTo(b.nombre));
      } else {
        final actualizado = await _repo.actualizarColegio(colegio);
        final idx = _adminColegios.indexWhere((c) => c.id == actualizado.id);
        if (idx != -1) _adminColegios[idx] = actualizado;
        if (_colegioActual?.id == actualizado.id) {
          _colegioActual = actualizado;
        }
      }
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> toggleVerificarColegio(
    String colegioId, {
    required bool verificado,
  }) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repo.actualizarVerificacionColegio(
        colegioId: colegioId,
        verificado: verificado,
      );
      final idx = _adminColegios.indexWhere((c) => c.id == colegioId);
      if (idx != -1) {
        _adminColegios[idx] = _adminColegios[idx].copyWith(
          verificado: verificado,
        );
      }
      return true;
    } catch (e) {
      _errorMessage = _formatError(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void _updateUserInList(Usuario updated) {
    final idx = _usuarios.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      _usuarios[idx] = updated;
    }
    if (_usuarioActual?.id == updated.id) {
      _usuarioActual = updated;
    }
  }
}
