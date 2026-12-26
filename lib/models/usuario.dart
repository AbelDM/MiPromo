enum EstadoVerificacion { pendiente, aprobado, rechazado }

enum RolSeccion { delegado, miembro }

class Usuario {
  final String id;
  final String nombreCompleto;
  final String correo;
  final String? fotoActualUrl;
  final String? fotoEscolarUrl;
  final String? ciudadActual;
  final String? ocupacion;
  final String? telefonoPublico;
  final String? whatsapp;
  final EstadoVerificacion estadoVerificacion;

  // Controles de privacidad por diseño
  final bool mostrarOcupacion;
  final bool mostrarCiudad;
  final bool mostrarWhatsapp;

  // Rol global de administrador de la plataforma
  final bool esAdmin;

  const Usuario({
    required this.id,
    required this.nombreCompleto,
    required this.correo,
    this.fotoActualUrl,
    this.fotoEscolarUrl,
    this.ciudadActual,
    this.ocupacion,
    this.telefonoPublico,
    this.whatsapp,
    this.estadoVerificacion = EstadoVerificacion.pendiente,
    this.mostrarOcupacion = true,
    this.mostrarCiudad = true,
    this.mostrarWhatsapp = false, // Desactivado por defecto
    this.esAdmin = false,
  });

  String get iniciales {
    final partes = nombreCompleto.trim().split(RegExp(r'\s+'));
    if (partes.isEmpty || partes.first.isEmpty) return 'MP';
    if (partes.length == 1) return partes.first.substring(0, 1).toUpperCase();
    return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
  }

  static EstadoVerificacion parseEstado(String? raw) {
    switch (raw) {
      case 'aprobado':
        return EstadoVerificacion.aprobado;
      case 'rechazado':
        return EstadoVerificacion.rechazado;
      default:
        return EstadoVerificacion.pendiente;
    }
  }

  static String estadoToDb(EstadoVerificacion estado) {
    switch (estado) {
      case EstadoVerificacion.aprobado:
        return 'aprobado';
      case EstadoVerificacion.rechazado:
        return 'rechazado';
      case EstadoVerificacion.pendiente:
        return 'pendiente';
    }
  }

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        id: json['id'] as String,
        nombreCompleto: json['nombre_completo'] as String? ?? '',
        correo: json['correo'] as String? ?? '',
        fotoActualUrl: json['foto_actual_url'] as String?,
        fotoEscolarUrl: json['foto_escolar_url'] as String?,
        ciudadActual: json['ciudad_actual'] as String?,
        ocupacion: json['ocupacion'] as String?,
        telefonoPublico: json['telefono_publico'] as String?,
        whatsapp: json['whatsapp'] as String?,
        estadoVerificacion: parseEstado(json['estado_verificacion'] as String?),
        mostrarOcupacion: json['mostrar_ocupacion'] as bool? ?? true,
        mostrarCiudad: json['mostrar_ciudad'] as bool? ?? true,
        mostrarWhatsapp: json['mostrar_whatsapp'] as bool? ?? false,
        esAdmin: (json['rol_global'] as String?) == 'admin' ||
            (json['es_admin'] as bool? ?? false),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre_completo': nombreCompleto,
        'correo': correo,
        'foto_actual_url': fotoActualUrl,
        'foto_escolar_url': fotoEscolarUrl,
        'ciudad_actual': ciudadActual,
        'ocupacion': ocupacion,
        'telefono_publico': telefonoPublico,
        'whatsapp': whatsapp,
        'estado_verificacion': estadoToDb(estadoVerificacion),
        'mostrar_ocupacion': mostrarOcupacion,
        'mostrar_ciudad': mostrarCiudad,
        'mostrar_whatsapp': mostrarWhatsapp,
        'es_admin': esAdmin,
      };

  Usuario copyWith({
    String? nombreCompleto,
    String? correo,
    String? fotoActualUrl,
    String? fotoEscolarUrl,
    String? ciudadActual,
    String? ocupacion,
    String? telefonoPublico,
    String? whatsapp,
    EstadoVerificacion? estadoVerificacion,
    bool? mostrarOcupacion,
    bool? mostrarCiudad,
    bool? mostrarWhatsapp,
    bool? esAdmin,
  }) {
    return Usuario(
      id: id,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      correo: correo ?? this.correo,
      fotoActualUrl: fotoActualUrl ?? this.fotoActualUrl,
      fotoEscolarUrl: fotoEscolarUrl ?? this.fotoEscolarUrl,
      ciudadActual: ciudadActual ?? this.ciudadActual,
      ocupacion: ocupacion ?? this.ocupacion,
      telefonoPublico: telefonoPublico ?? this.telefonoPublico,
      whatsapp: whatsapp ?? this.whatsapp,
      estadoVerificacion: estadoVerificacion ?? this.estadoVerificacion,
      mostrarOcupacion: mostrarOcupacion ?? this.mostrarOcupacion,
      mostrarCiudad: mostrarCiudad ?? this.mostrarCiudad,
      mostrarWhatsapp: mostrarWhatsapp ?? this.mostrarWhatsapp,
      esAdmin: esAdmin ?? this.esAdmin,
    );
  }
}

class MiembroSeccion {
  final String id;
  final String usuarioId;
  final String seccionId;
  final RolSeccion rol;

  const MiembroSeccion({
    required this.id,
    required this.usuarioId,
    required this.seccionId,
    this.rol = RolSeccion.miembro,
  });

  factory MiembroSeccion.fromJson(Map<String, dynamic> json) => MiembroSeccion(
        id: json['id'] as String,
        usuarioId: json['usuario_id'] as String,
        seccionId: json['seccion_id'] as String,
        rol: (json['rol'] as String?) == 'delegado'
            ? RolSeccion.delegado
            : RolSeccion.miembro,
      );
}
