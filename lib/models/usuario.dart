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
  });

  String get iniciales {
    final partes = nombreCompleto.trim().split(RegExp(r'\s+'));
    if (partes.isEmpty || partes.first.isEmpty) return 'MP';
    if (partes.length == 1) return partes.first.substring(0, 1).toUpperCase();
    return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
  }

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
}
