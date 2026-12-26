import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';
import 'supabase_repository.dart';

/// Estado global de MiPromo conectado a Supabase (Auth, PostgREST y Storage).
class AppState extends ChangeNotifier {
  final SupabaseRepository _repo = SupabaseRepository();

  bool _initializing = true;
  bool _busy = false;
  String? _errorMessage;

  bool _isAuthenticated = false;
  bool _needsOnboarding = false;

  Colegio? _colegioActual;
  Promocion? _promocionActual;
  List<Seccion> _secciones = [];
  List<Usuario> _usuarios = [];
  List<MiembroSeccion> _miembros = [];
  List<Evento> _eventos = [];
  List<AsistenciaEvento> _asistencias = [];
  List<Recuerdo> _recuerdos = [];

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

  List<Colegio> get adminColegios => List.unmodifiable(_adminColegios);
  List<Promocion> get adminPromociones => List.unmodifiable(_adminPromociones);
  List<Usuario> get adminUsuarios => List.unmodifiable(_adminUsuarios);
  List<Usuario> get adminSolicitudesPendientes => _adminUsuarios
      .where((u) => u.estadoVerificacion == EstadoVerificacion.pendiente)
      .toList();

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
  // INICIALIZACIÓN Y SESIÓN
  // ===========================================================================

  Future<void> initializeSession() async {
    _initializing = true;
    notifyListeners();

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
    _seccionActualId = data.miSeccionId;
    _secciones = List<Seccion>.from(data.secciones);
    _usuarios = List<Usuario>.from(data.usuarios);
    _miembros = List<MiembroSeccion>.from(data.miembros);
    _eventos = List<Evento>.from(data.eventos);
    _asistencias = List<AsistenciaEvento>.from(data.asistencias);
    _recuerdos = List<Recuerdo>.from(data.recuerdos);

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

  Future<void> logout() async {
    try {
      await _repo.signOut();
    } catch (_) {
      // Limpia el estado local incluso si no hay conexión
    }
    _isAuthenticated = false;
    _needsOnboarding = false;
    _usuarioActual = null;
    _colegioActual = null;
    _promocionActual = null;
    _seccionActualId = null;
    _secciones = [];
    _usuarios = [];
    _miembros = [];
    _eventos = [];
    _asistencias = [];
    _recuerdos = [];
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

  /// Devuelve `true` si creó una sección nueva (aprobado como Delegado),
  /// `false` si se unió a una existente (estado pendiente), o `null` si hubo error.
  Future<bool?> completeOnboarding({
    required String nombreColegio,
    required String ciudadColegio,
    required int anioEgreso,
    required String nombrePromo,
    required String nombreSeccion,
  }) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repo.completarOnboarding(
        nombreColegio: nombreColegio,
        ciudadColegio: ciudadColegio,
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

    // Actualización optimista para respuesta inmediata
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
  // GALERÍA DE RECUERDOS (COMPRESIÓN + STORAGE `galeria_recuerdos`)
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
  // PERFIL, PRIVACIDAD Y STORAGE `fotos_perfil`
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
  // PANEL DE DELEGADO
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
    required String tutorNombre,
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
        seccionId: _seccionActualId,
        tutorNombre: tutorNombre,
      );
      _promocionActual = promo.copyWith(
        nombrePromo: nombrePromo.trim(),
        himnoOCancion: himnoOCancion.trim(),
      );
      if (_seccionActualId != null) {
        final idx = _secciones.indexWhere((s) => s.id == _seccionActualId);
        if (idx != -1) {
          _secciones[idx] = _secciones[idx].copyWith(
            tutorNombre: tutorNombre.trim(),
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
        final c = _adminColegios[idx];
        _adminColegios[idx] = Colegio(
          id: c.id,
          nombre: c.nombre,
          ciudad: c.ciudad,
          logoUrl: c.logoUrl,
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
