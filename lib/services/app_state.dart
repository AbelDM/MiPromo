import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'mock_data.dart';

/// Estado global ligero de MiPromo (Provider).
/// En esta Fase 1 (MVP) opera sobre datos de prueba realistas y está preparado
/// para conectarse a Supabase manteniendo exactamente las mismas entidades.
class AppState extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _needsOnboarding = false;

  late Colegio _colegioActual;
  late Promocion _promocionActual;
  late List<Seccion> _secciones;
  late List<Usuario> _usuarios;
  late List<MiembroSeccion> _miembros;
  late List<Evento> _eventos;
  late List<AsistenciaEvento> _asistencias;
  late List<Recuerdo> _recuerdos;

  Usuario? _usuarioActual;
  String? _seccionActualId;

  AppState() {
    _loadMockData();
  }

  void _loadMockData() {
    _colegioActual = MockData.colegios.first;
    _promocionActual = MockData.promocionDemo;
    _secciones = List<Seccion>.from(MockData.seccionesDemo);
    _usuarios = List<Usuario>.from(MockData.usuariosDemo);
    _miembros = List<MiembroSeccion>.from(MockData.miembrosDemo);
    _eventos = List<Evento>.from(MockData.eventosDemo);
    _asistencias = List<AsistenciaEvento>.from(MockData.asistenciasDemo);
    _recuerdos = List<Recuerdo>.from(MockData.recuerdosDemo);
  }

  // Getters principales
  bool get isAuthenticated => _isAuthenticated;
  bool get needsOnboarding => _needsOnboarding;
  bool get isPendingApproval =>
      _usuarioActual?.estadoVerificacion == EstadoVerificacion.pendiente;

  Colegio get colegioActual => _colegioActual;
  Promocion get promocionActual => _promocionActual;
  List<Seccion> get secciones => List.unmodifiable(_secciones);
  Usuario? get usuarioActual => _usuarioActual;

  Seccion? get miSeccion {
    if (_seccionActualId == null) return null;
    try {
      return _secciones.firstWhere((s) => s.id == _seccionActualId);
    } catch (_) {
      return _secciones.isNotEmpty ? _secciones.first : null;
    }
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

  /// Ingreso rápido como Delegado demo (Abel Daza — 5to "A") para probar todo el MVP.
  void loginAsDemoDelegado() {
    _loadMockData();
    _usuarioActual = _usuarios.firstWhere((u) => u.id == 'usr-1');
    _seccionActualId = 'sec-5a';
    _isAuthenticated = true;
    _needsOnboarding = false;
    notifyListeners();
  }

  /// Ingreso rápido como exalumno estándar (Fiorella Huamán — 5to "A").
  void loginAsDemoMiembro() {
    _loadMockData();
    _usuarioActual = _usuarios.firstWhere((u) => u.id == 'usr-2');
    _seccionActualId = 'sec-5a';
    _isAuthenticated = true;
    _needsOnboarding = false;
    notifyListeners();
  }

  /// Inicio de sesión / registro con correo y contraseña que lleva al Onboarding jerárquico.
  void registerWithEmail({
    required String nombreCompleto,
    required String correo,
  }) {
    final nuevoId = 'usr-${DateTime.now().millisecondsSinceEpoch}';
    final nuevoUsuario = Usuario(
      id: nuevoId,
      nombreCompleto: nombreCompleto.trim(),
      correo: correo.trim(),
      estadoVerificacion: EstadoVerificacion.pendiente,
      mostrarOcupacion: true,
      mostrarCiudad: true,
      mostrarWhatsapp: false,
    );
    _usuarios.add(nuevoUsuario);
    _usuarioActual = nuevoUsuario;
    _isAuthenticated = true;
    _needsOnboarding = true;
    notifyListeners();
  }

  /// Completa el flujo jerárquico: Colegio -> Año -> Promoción -> Sección.
  /// Si la sección ya existe, el usuario queda en estado `pendiente`.
  /// Si no existe, se crea y el usuario se convierte automáticamente en el primer Delegado.
  bool completeOnboarding({
    required String nombreColegio,
    required String ciudadColegio,
    required int anioEgreso,
    required String nombrePromo,
    required String nombreSeccion,
  }) {
    final user = _usuarioActual;
    if (user == null) return false;

    final seccionNormalizada = nombreSeccion.trim().toLowerCase();
    final seccionExistente = _secciones.where((s) {
      final mismoAnio = _promocionActual.anioEgreso == anioEgreso;
      final mismoColegio = _colegioActual.nombre.toLowerCase() ==
          nombreColegio.trim().toLowerCase();
      return mismoColegio &&
          mismoAnio &&
          s.nombreSeccion.toLowerCase() == seccionNormalizada;
    }).toList();

    if (seccionExistente.isNotEmpty) {
      // Sección existente -> queda pendiente hasta aprobación del Delegado
      final sec = seccionExistente.first;
      _seccionActualId = sec.id;
      _miembros.add(
        MiembroSeccion(
          id: 'm-${DateTime.now().millisecondsSinceEpoch}',
          usuarioId: user.id,
          seccionId: sec.id,
          rol: RolSeccion.miembro,
        ),
      );
      _updateUserInList(
        user.copyWith(estadoVerificacion: EstadoVerificacion.pendiente),
      );
      _needsOnboarding = false;
      notifyListeners();
      return false; // Quedó pendiente
    } else {
      // Sección nueva -> el usuario la crea y se vuelve primer Delegado
      _colegioActual = Colegio(
        id: 'col-${DateTime.now().millisecondsSinceEpoch}',
        nombre: nombreColegio.trim(),
        ciudad: ciudadColegio.trim().isEmpty
            ? 'Lima, Perú'
            : ciudadColegio.trim(),
        verificado: false,
      );
      _promocionActual = Promocion(
        id: 'promo-$anioEgreso',
        colegioId: _colegioActual.id,
        anioEgreso: anioEgreso,
        nombrePromo: nombrePromo.trim(),
      );
      final nuevaSeccion = Seccion(
        id: 'sec-${DateTime.now().millisecondsSinceEpoch}',
        promocionId: _promocionActual.id,
        nombreSeccion: nombreSeccion.trim(),
        delegadoUserId: user.id,
      );
      _secciones.add(nuevaSeccion);
      _seccionActualId = nuevaSeccion.id;
      _miembros.add(
        MiembroSeccion(
          id: 'm-${DateTime.now().millisecondsSinceEpoch}',
          usuarioId: user.id,
          seccionId: nuevaSeccion.id,
          rol: RolSeccion.delegado,
        ),
      );
      _updateUserInList(
        user.copyWith(estadoVerificacion: EstadoVerificacion.aprobado),
      );
      _needsOnboarding = false;
      notifyListeners();
      return true; // Aprobado automáticamente como primer Delegado
    }
  }

  /// Permite simular que el Delegado aprobó al usuario (solo para pruebas en demo).
  void simulateDelegadoApprovalForCurrentUser() {
    final user = _usuarioActual;
    if (user == null) return;
    _updateUserInList(
      user.copyWith(estadoVerificacion: EstadoVerificacion.aprobado),
    );
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _needsOnboarding = false;
    _usuarioActual = null;
    _seccionActualId = null;
    notifyListeners();
  }

  // --- Directorio / Anuario ---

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

  // --- Eventos y RSVP ---

  EstadoAsistencia? getMiAsistencia(String eventoId) {
    final user = _usuarioActual;
    if (user == null) return null;
    try {
      return _asistencias
          .firstWhere((a) => a.eventoId == eventoId && a.usuarioId == user.id)
          .estado;
    } catch (_) {
      return null;
    }
  }

  int countAsistencia(String eventoId, EstadoAsistencia estado) {
    return _asistencias
        .where((a) => a.eventoId == eventoId && a.estado == estado)
        .length;
  }

  void setAsistencia(String eventoId, EstadoAsistencia estado) {
    final user = _usuarioActual;
    if (user == null) return;
    _asistencias.removeWhere(
      (a) => a.eventoId == eventoId && a.usuarioId == user.id,
    );
    _asistencias.add(
      AsistenciaEvento(
        id: 'a-${DateTime.now().millisecondsSinceEpoch}',
        eventoId: eventoId,
        usuarioId: user.id,
        estado: estado,
      ),
    );
    notifyListeners();
  }

  // --- Galería de Recuerdos ---

  List<Recuerdo> getRecuerdosPorCategoria(CategoriaRecuerdo? categoria) {
    if (categoria == null) return List.unmodifiable(_recuerdos);
    return _recuerdos.where((r) => r.categoria == categoria).toList();
  }

  void agregarRecuerdo({
    required CategoriaRecuerdo categoria,
    required String descripcionCorta,
    required int anioFoto,
    String? localFilePath,
    String? imagenUrl,
  }) {
    final user = _usuarioActual;
    if (user == null) return;
    final nuevo = Recuerdo(
      id: 'rec-${DateTime.now().millisecondsSinceEpoch}',
      promocionId: _promocionActual.id,
      seccionId: _seccionActualId,
      usuarioId: user.id,
      autorNombre: user.nombreCompleto,
      imagenUrl: imagenUrl ??
          'https://images.unsplash.com/photo-1529156069898-49953e39b3ac?w=800&q=75',
      categoria: categoria,
      descripcionCorta: descripcionCorta.trim(),
      anioFoto: anioFoto,
      localFilePath: localFilePath,
    );
    _recuerdos.insert(0, nuevo);
    notifyListeners();
  }

  // --- Perfil y Control de Privacidad ---

  void actualizarPerfil({
    required String nombreCompleto,
    String? ocupacion,
    String? ciudadActual,
    String? whatsapp,
    String? fotoActualUrl,
    String? fotoEscolarUrl,
    bool? mostrarOcupacion,
    bool? mostrarCiudad,
    bool? mostrarWhatsapp,
  }) {
    final user = _usuarioActual;
    if (user == null) return;
    final actualizado = user.copyWith(
      nombreCompleto: nombreCompleto.trim(),
      ocupacion: ocupacion?.trim(),
      ciudadActual: ciudadActual?.trim(),
      whatsapp: whatsapp?.trim(),
      fotoActualUrl: fotoActualUrl,
      fotoEscolarUrl: fotoEscolarUrl,
      mostrarOcupacion: mostrarOcupacion,
      mostrarCiudad: mostrarCiudad,
      mostrarWhatsapp: mostrarWhatsapp,
    );
    _updateUserInList(actualizado);
    notifyListeners();
  }

  void togglePrivacidad({
    bool? mostrarOcupacion,
    bool? mostrarCiudad,
    bool? mostrarWhatsapp,
  }) {
    final user = _usuarioActual;
    if (user == null) return;
    final actualizado = user.copyWith(
      mostrarOcupacion: mostrarOcupacion,
      mostrarCiudad: mostrarCiudad,
      mostrarWhatsapp: mostrarWhatsapp,
    );
    _updateUserInList(actualizado);
    notifyListeners();
  }

  // --- Panel de Delegado ---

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

  void resolverSolicitud(String usuarioId, {required bool aprobar}) {
    final idx = _usuarios.indexWhere((u) => u.id == usuarioId);
    if (idx == -1) return;
    _usuarios[idx] = _usuarios[idx].copyWith(
      estadoVerificacion: aprobar
          ? EstadoVerificacion.aprobado
          : EstadoVerificacion.rechazado,
    );
    notifyListeners();
  }

  void actualizarDatosPromocionYSeccion({
    required String nombrePromo,
    required String himnoOCancion,
    required String tutorNombre,
  }) {
    _promocionActual = _promocionActual.copyWith(
      nombrePromo: nombrePromo.trim(),
      himnoOCancion: himnoOCancion.trim(),
    );
    final secId = _seccionActualId;
    if (secId != null) {
      final idx = _secciones.indexWhere((s) => s.id == secId);
      if (idx != -1) {
        _secciones[idx] = _secciones[idx].copyWith(
          tutorNombre: tutorNombre.trim(),
        );
      }
    }
    notifyListeners();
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
