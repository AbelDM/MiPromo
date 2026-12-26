enum AlcancePublicacion { colegio, promocion, seccion }

enum TipoPublicacion { publicacion, anuncio }

class Publicacion {
  final String id;
  final String colegioId;
  final String? promocionId;
  final String? seccionId;
  final String usuarioId;
  final String autorNombre;
  final String? autorFotoUrl;
  final AlcancePublicacion alcance;
  final TipoPublicacion tipo;
  final bool esFijado;
  final String contenido;
  final String? imagenUrl;
  final DateTime createdAt;

  const Publicacion({
    required this.id,
    required this.colegioId,
    this.promocionId,
    this.seccionId,
    required this.usuarioId,
    required this.autorNombre,
    this.autorFotoUrl,
    required this.alcance,
    required this.tipo,
    this.esFijado = false,
    required this.contenido,
    this.imagenUrl,
    required this.createdAt,
  });

  bool get esAnuncio => tipo == TipoPublicacion.anuncio;

  static AlcancePublicacion parseAlcance(String? raw) {
    switch (raw) {
      case 'colegio':
        return AlcancePublicacion.colegio;
      case 'promocion':
        return AlcancePublicacion.promocion;
      default:
        return AlcancePublicacion.seccion;
    }
  }

  static String alcanceToDb(AlcancePublicacion alcance) {
    switch (alcance) {
      case AlcancePublicacion.colegio:
        return 'colegio';
      case AlcancePublicacion.promocion:
        return 'promocion';
      case AlcancePublicacion.seccion:
        return 'seccion';
    }
  }

  static TipoPublicacion parseTipo(String? raw) {
    return raw == 'anuncio'
        ? TipoPublicacion.anuncio
        : TipoPublicacion.publicacion;
  }

  static String tipoToDb(TipoPublicacion tipo) {
    return tipo == TipoPublicacion.anuncio ? 'anuncio' : 'publicacion';
  }

  factory Publicacion.fromJson(
    Map<String, dynamic> json, {
    String? autorNombreFallback,
    String? autorFotoFallback,
  }) {
    final usuarioJoin = json['usuarios'] as Map<String, dynamic>?;
    return Publicacion(
      id: json['id'] as String,
      colegioId: json['colegio_id'] as String,
      promocionId: json['promocion_id'] as String?,
      seccionId: json['seccion_id'] as String?,
      usuarioId: json['usuario_id'] as String,
      autorNombre: usuarioJoin?['nombre_completo'] as String? ??
          autorNombreFallback ??
          'Exalumno',
      autorFotoUrl:
          usuarioJoin?['foto_actual_url'] as String? ?? autorFotoFallback,
      alcance: parseAlcance(json['alcance'] as String?),
      tipo: parseTipo(json['tipo'] as String?),
      esFijado: json['es_fijado'] as bool? ?? false,
      contenido: json['contenido'] as String? ?? '',
      imagenUrl: json['imagen_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : DateTime.now(),
    );
  }
}
